-- Notificações: nvim-notify turbinado para observabilidade.
-- - histórico em memória (inclui notificações silenciadas pelo DND)
-- - log persistente em ~/.local/state/nvim/notify.log (com rotação)
-- - modo "não perturbe" (DND)
-- - visualizador de histórico e comandos de inspeção

local notify = require "notify"

local levels = vim.log.levels

local level_name = {}
for name, value in pairs(levels) do
  if type(value) == "number" then
    level_name[value] = name
  end
end

local state_dir = vim.fn.stdpath "state"
local log_file = state_dir .. "/notify.log"
local log_limit = 2 * 1024 * 1024 -- 2 MB
local history = {}
local history_limit = 500

vim.g.notify_dnd = vim.g.notify_dnd or false

-- Rotação simples: se o log passar de 2 MB, guarda uma cópia .1.
do
  local stat = (vim.uv or vim.loop).fs_stat(log_file)
  if stat and stat.size > log_limit then
    pcall((vim.uv or vim.loop).fs_rename, log_file, log_file .. ".1")
  end
end

local function normalize_message(message)
  if type(message) == "table" then
    return table.concat(message, "\n")
  end
  return tostring(message)
end

local function record(message, level, opts)
  local entry = {
    time = os.time(),
    level = level_name[level] or "INFO",
    title = opts.title or "",
    message = normalize_message(message),
  }

  table.insert(history, entry)
  if #history > history_limit then
    table.remove(history, 1)
  end

  local time = os.date("%Y-%m-%d %H:%M:%S", entry.time)
  local title = entry.title ~= "" and (entry.title .. ": ") or ""
  local line = ("[%s] %-5s %s%s"):format(time, entry.level, title, entry.message:gsub("\n", " ⏎ "))
  pcall(vim.fn.writefile, { line }, log_file, "a")

  return entry
end

-- timeout proporcional à gravidade
local timeouts = {
  [levels.TRACE] = 2000,
  [levels.DEBUG] = 2500,
  [levels.INFO] = 3500,
  [levels.WARN] = 6000,
  [levels.ERROR] = 10000,
}

-- configuração visual do nvim-notify
notify.setup {
  stages = "fade_in_slide_out",
  render = "compact",
  fps = 60,
  top_down = true, -- canto superior direito, empilhando para baixo
  timeout = 3500,
  merge_duplicates = true,
  minimum_width = 40,
  max_width = function()
    return math.max(40, math.floor(vim.o.columns * 0.45))
  end,
  max_height = function()
    return math.max(5, math.floor(vim.o.lines * 0.4))
  end,
  background_colour = function()
    local float = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false })
    local normal = vim.api.nvim_get_hl(0, { name = "Normal", link = false })
    local bg = float.bg or normal.bg
    return bg and ("#%06x"):format(bg) or "#1F1F1F"
  end,
  icons = {
    ERROR = "",
    WARN = "",
    INFO = "",
    DEBUG = "",
    TRACE = "✎",
  },
  time_formats = {
    notification = "%H:%M:%S",
    notification_history = "%Y-%m-%d %H:%M:%S",
  },
}

-- wrapper: registra tudo, aplica DND e timeouts por nível
local function dispatch(message, level, opts)
  opts = vim.tbl_extend("force", {}, opts or {})
  local lvl = type(level) == "string" and levels[level:upper()] or (level or levels.INFO)
  lvl = lvl or levels.INFO

  if not opts.hide_from_history then
    record(message, lvl, opts)
  end

  if vim.g.notify_dnd and lvl < levels.ERROR then
    return
  end

  if opts.timeout == nil then
    opts.timeout = timeouts[lvl] or 3500
  end

  return notify.notify(message, lvl, opts)
end

vim.notify = dispatch

-- ---------------------------------------------------------------------------
-- Comandos e visualizador
-- ---------------------------------------------------------------------------

local hl_by_level = {
  ERROR = "DiagnosticError",
  WARN = "DiagnosticWarn",
  INFO = "DiagnosticInfo",
  DEBUG = "DiagnosticHint",
  TRACE = "Comment",
}

local function open_history()
  local lines = {}
  local highlights = {}

  -- mais recentes primeiro
  for i = #history, 1, -1 do
    local entry = history[i]
    local time = os.date("%Y-%m-%d %H:%M:%S", entry.time)
    local title = entry.title ~= "" and (entry.title .. ": ") or ""
    local prefix = ("%s  %-5s  "):format(time, entry.level)
    local text = prefix .. title .. entry.message:gsub("\n", " ⏎ ")

    table.insert(lines, text)
    table.insert(highlights, {
      line = #lines - 1,
      col_start = 0,
      col_end = #prefix,
      hl = hl_by_level[entry.level] or "Normal",
    })
  end

  if #lines == 0 then
    lines = { "Nenhuma notificação registrada nesta sessão." }
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
  vim.api.nvim_set_option_value("bufhidden", "wipe", { buf = buf })
  vim.api.nvim_set_option_value("filetype", "markdown", { buf = buf })

  for _, h in ipairs(highlights) do
    pcall(vim.api.nvim_buf_add_highlight, buf, -1, h.hl, h.line, h.col_start, h.col_end)
  end

  local width = math.min(math.max(60, math.floor(vim.o.columns * 0.75)), vim.o.columns - 4)
  local height = math.min(math.max(5, #lines), math.floor(vim.o.lines * 0.65))
  local row = math.floor((vim.o.lines - height) / 2) - 1
  local col = math.floor((vim.o.columns - width) / 2)

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    row = math.max(row, 0),
    col = math.max(col, 0),
    style = "minimal",
    border = "rounded",
    title = " Notificações ",
    title_pos = "center",
  })

  vim.wo[win].wrap = true

  local function close()
    if vim.api.nvim_win_is_valid(win) then
      vim.api.nvim_win_close(win, true)
    end
  end

  vim.keymap.set("n", "q", close, { buffer = buf, nowait = true })
  vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true })
end

local function clear_history()
  history = {}
  pcall(notify.clear_history)
  vim.notify("Histórico de notificações limpo", levels.INFO, { title = "NvDigz" })
end

local function toggle_dnd()
  vim.g.notify_dnd = not vim.g.notify_dnd
  notify.notify(
    vim.g.notify_dnd and "DND ativado: notificações INFO/DEBUG/WARN silenciadas" or "DND desativado",
    levels.INFO,
    { title = "Notificações", timeout = 2500 }
  )
end

local function open_log()
  if vim.fn.filereadable(log_file) == 0 then
    vim.notify("Log de notificações ainda não existe: " .. log_file, levels.INFO, { title = "NvDigz" })
    return
  end
  vim.cmd("vsplit " .. vim.fn.fnameescape(log_file))
end

local function test_levels()
  for _, name in ipairs { "TRACE", "DEBUG", "INFO", "WARN", "ERROR" } do
    vim.notify("Notificação de teste: " .. name, levels[name], { title = "NvDigz" })
  end
end

vim.api.nvim_create_user_command("NvNotifyHistory", open_history, { desc = "Mostrar histórico de notificações" })
vim.api.nvim_create_user_command("NvNotifyClear", clear_history, { desc = "Limpar histórico de notificações" })
vim.api.nvim_create_user_command("NvNotifyDnd", toggle_dnd, { desc = "Alternar modo não perturbe" })
vim.api.nvim_create_user_command("NvNotifyLog", open_log, { desc = "Abrir log persistente de notificações" })
vim.api.nvim_create_user_command("NvNotifyTest", test_levels, { desc = "Emitir notificações de teste" })

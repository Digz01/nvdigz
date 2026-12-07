-- Módulos extras da statusline do NvDigz.
-- A statusline do NvChad mescla estes módulos com os do tema "vscode".

local M = {}

local function statusline_win()
  local win = vim.g.statusline_winid or 0
  if win ~= 0 and vim.api.nvim_win_is_valid(win) then
    return win
  end
  return vim.api.nvim_get_current_win()
end

-- porcentagem da linha atual: " 42%"
M.percent = function()
  if vim.o.columns < 70 then
    return ""
  end

  local win = statusline_win()
  local buf = vim.api.nvim_win_get_buf(win)
  local row = vim.api.nvim_win_get_cursor(win)[1]
  local total = vim.api.nvim_buf_line_count(buf)
  local pct = total > 0 and math.floor(row / total * 100) or 0

  return ("%%#StText# %3d%%%% "):format(pct)
end

-- horário atual: "󰥔 14:32"
M.clock = function()
  if vim.o.columns < 60 then
    return ""
  end

  return "%#St_Mode# 󰥔 " .. os.date "%H:%M" .. " "
end

-- Mantém o relógio atualizado mesmo sem atividade no editor.
if not vim.g.nvdigz_statusline_timer then
  vim.g.nvdigz_statusline_timer = vim.fn.timer_start(20000, function()
    pcall(vim.cmd.redrawstatus)
  end, { ["repeat"] = -1 })
end

return M

require "nvchad.autocmds"

local group = vim.api.nvim_create_augroup("NvDigz", { clear = true })

-- Python: ativa .venv/venv/env do projeto automaticamente.
-- Guardamos o PATH base para nunca empilhar o mesmo venv várias vezes.
local base_path = vim.env.PATH
local current_venv

local function find_venv()
  local root = vim.fs.root(0, { ".venv", "venv", "env" })
  if not root then
    root = vim.fs.root(vim.fn.getcwd(), { ".venv", "venv", "env" })
  end
  if not root then
    return nil
  end

  for _, name in ipairs { ".venv", "venv", "env" } do
    local path = vim.fs.joinpath(root, name)
    if vim.fn.isdirectory(path) == 1 then
      return path
    end
  end
end

local function activate_venv()
  local venv = find_venv()
  if venv == current_venv then
    return
  end

  current_venv = venv
  if venv then
    vim.env.VIRTUAL_ENV = venv
    vim.env.PATH = venv .. "/bin:" .. base_path
    vim.notify("venv: " .. vim.fn.fnamemodify(venv, ":~"), vim.log.levels.INFO, { title = "Python" })
  else
    vim.env.VIRTUAL_ENV = nil
    vim.env.PATH = base_path
  end
end

vim.api.nvim_create_autocmd({ "VimEnter", "DirChanged" }, {
  group = group,
  desc = "Ativa a virtualenv do projeto",
  callback = activate_venv,
})

vim.api.nvim_create_autocmd("TermOpen", {
  group = group,
  desc = "Esconde números em terminais",
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

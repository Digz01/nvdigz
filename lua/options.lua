require "nvchad.options"

local o = vim.o
local indent = 2

-- edição
-- Histórico persistente: grava a árvore de undo em disco, então Ctrl-r/`u`
-- continuam funcionando depois de fechar o arquivo e reiniciar o computador.
local undo_dir = vim.fn.stdpath "state" .. "/undo"
vim.fn.mkdir(undo_dir, "p")
o.undodir = undo_dir
o.undofile = true
o.undolevels = 100000 -- profundidade da árvore de undo por arquivo
o.undoreload = 1000000 -- preserva undo mesmo ao recarregar arquivos grandes
o.history = 10000 -- histórico de comandos (: e busca)
o.cursorlineopt = "both"
o.tabstop = indent
o.softtabstop = indent
o.shiftwidth = indent
o.expandtab = true
o.smartindent = true

-- interface
o.cmdheight = 0
o.laststatus = 3
o.scrolloff = 10
o.signcolumn = "yes"
o.list = true
o.listchars = "eol:↵,tab:▸ ,trail:·,nbsp:␣"
o.confirm = true
o.splitright = true
o.splitbelow = true
o.updatetime = 250
o.timeoutlen = 400

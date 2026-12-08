-- NvDigz — customizações sobre o core oficial do NvChad v2.5
-- O install.sh clona o core em lua/nvchad/ (ignorado pelo Git).
-- Sem o core local, usamos o plugin oficial como fallback.

vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- Binários instalados pelo Mason (LSPs, formatadores, DAP) disponíveis no PATH.
vim.env.PATH = vim.fn.stdpath "data" .. "/mason/bin:" .. vim.env.PATH

-- bootstrap do lazy.nvim
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

local config_dir = vim.fn.stdpath "config"
local has_local_core = vim.uv.fs_stat(config_dir .. "/lua/nvchad/plugins/init.lua") ~= nil

local core
if has_local_core then
  -- core oficial clonado pelo install.sh em lua/nvchad/
  core = { import = "nvchad.plugins" }
else
  -- fallback para usar o repositório sem rodar o instalador
  core = {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  }
end

require("lazy").setup({
  core,
  { import = "plugins" },
}, lazy_config)

-- tema (base46)
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"
require "configs.neovide"

vim.schedule(function()
  require "mappings"
end)

-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

local statusline = require "configs.statusline"

M.base46 = {
  theme = "obsidian-ember",
  transparency = true,

  hl_override = {
    ["@comment"] = { fg = "#BABAB6", italic = true, bold = true, underline = true },
    Comment = { italic = true, bold = true, underline = true },

    CursorLine = { bg = "#1F1F1F" },

    Keyword = { italic = true },
    ["@keyword"] = { italic = true },
    ["@keyword.operator"] = { italic = true },
    ["@variable.parameter"] = { italic = true, bold = true },
    ["@string.documentation"] = { italic = true },

    ["@function"] = { italic = true },
    ["@function.name"] = { italic = true },
    ["@function.definition"] = { italic = true },
  },
}

M.nvdash = {
  load_on_startup = true,

  header = {
    "▓█████▄  ██▓  ▄████ ▒███████▒",
    "▒██▀ ██▌▓██▒ ██▒ ▀█▒▒ ▒ ▒ ▄▀░",
    "░██   █▌▒██▒▒██░▄▄▄░░ ▒ ▄▀▒░ ",
    "░▓█▄   ▌░██░░▓█  ██▓  ▄▀▒   ░",
    "░▒████▓ ░██░░▒▓███▀▒▒███████▒",
    " ▒▒▓  ▒ ░▓   ░▒   ▒ ░▒▒ ▓░▒░▒",
    " ░ ▒  ▒  ▒ ░  ░   ░ ░░▒ ▒ ░ ▒",
    " ░ ░  ░  ▒ ░░ ░   ░ ░ ░ ░ ░ ░",
    "   ░     ░        ░   ░ ░    ",
    " ░                  ░        ",
    "                             ",
    "            @fck u           ",
    "                             ",
  },
}
M.ui = {
  tabufline = {
    enabled = true,
    lazyload = false,
    show_numbers = false,
  },
  statusline = {
    theme = "vscode",
    separator_style = "arrow",
    order = {
      "mode",
      "file",
      "git",
      "%=",
      "lsp_msg",
      "%=",
      "diagnostics",
      "lsp",
      "percent",
      "cursor",
      "clock",
      "cwd",
    },
    modules = {
      percent = statusline.percent,
      clock = statusline.clock,
    },
  },
  telescope = { style = "bordered" },

  cmp = {
    icons = true,
    lspkind_text = false,
    style = "default", -- default/flat_light/flat_dark/atom/atom_colored
    border_color = "black", -- only applicable for "default" style, use color names from base30 variables
    selected_item_bg = "colored", -- colored / simple
    format_colors = true,
  },
}

return M

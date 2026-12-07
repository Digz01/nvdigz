-- Integração com nvim-platformio.lua
-- Docs: :help PlatformIO
vim.g.pioConfig = {
  lsp = "clangd",
  clangd_source = "compiledb", -- gera compile_commands.json via `pio run -t compiledb`
  picker_backend = "telescope",
  menu_key = "<leader>P", -- grupo completo no which-key
  menu_name = "PlatformIO",
  debug = false,
}

local ok, platformio = pcall(require, "platformio")
if ok then
  platformio.setup(vim.g.pioConfig)
else
  vim.notify("nvim-platformio.lua não encontrado", vim.log.levels.ERROR, { title = "PlatformIO" })
end

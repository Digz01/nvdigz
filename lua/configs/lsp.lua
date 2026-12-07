-- Configuração central de LSP (estilo nativo do Neovim 0.11+).
-- NvChad cuida dos diagnósticos, do lua_ls e dos keymaps básicos.
local nvchad_lsp = require "nvchad.configs.lspconfig"

nvchad_lsp.defaults()

-- Capabilities do blink.cmp (completion, snippets, resolve etc.)
local capabilities = require("blink.cmp").get_lsp_capabilities(nil, true)

vim.lsp.config("*", {
  capabilities = capabilities,
  on_init = nvchad_lsp.on_init,
})

local mason_bin = vim.fn.stdpath "data" .. "/mason/bin/"

local function bin(name)
  local path = vim.fn.exepath(name)
  return path ~= "" and path or (mason_bin .. name)
end

-- Interpretador Python: usa a virtualenv ativa ou a do projeto.
local function python_path()
  if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
    return vim.env.VIRTUAL_ENV .. "/bin/python"
  end

  local root = vim.fs.root(0, { ".venv", "venv", "env" }) or vim.fn.getcwd()
  for _, name in ipairs { ".venv", "venv", "env" } do
    local candidate = vim.fs.joinpath(root, name, "bin", "python")
    if vim.fn.executable(candidate) == 1 then
      return candidate
    end
  end

  return vim.fn.exepath "python3"
end

local schemas = {}
do
  local ok, schemastore = pcall(require, "schemastore")
  if ok then
    schemas = schemastore.json.schemas()
  end
end

-- O clangd precisa achar os compiladores do PlatformIO (comando do
-- compile_commands.json usa o nome do cross-compiler, ex.: xtensa-esp32s3-elf-g++).
local clangd_env = nil
do
  local pio_home = vim.env.PLATFORMIO_CORE_DIR or vim.fs.joinpath(vim.env.HOME, ".platformio")
  local toolchains = vim.fn.globpath(vim.fs.joinpath(pio_home, "packages"), "toolchain-*/bin", false, true)
  if #toolchains > 0 then
    clangd_env = { PATH = table.concat(toolchains, ":") .. ":" .. vim.env.PATH }
  end
end

local servers = {
  clangd = {
    cmd = {
      bin "clangd",
      "--background-index",
      "--header-insertion=never",
      "--query-driver=**", -- confia nos compiladores do PlatformIO
      "--clang-tidy",
      "--completion-style=detailed",
    },
    filetypes = { "c", "cpp", "objc", "objcpp", "cuda", "proto" },
    root_markers = { "compile_commands.json", "compile_flags.txt", ".clangd", "platformio.ini", ".git" },
    cmd_env = clangd_env,
  },

  pyright = {
    before_init = function(_, config)
      config.settings = config.settings or {}
      config.settings.python = config.settings.python or {}
      config.settings.python.pythonPath = python_path()
    end,
    settings = {
      python = {
        analysis = {
          autoSearchPaths = true,
          useLibraryCodeForTypes = true,
          diagnosticMode = "openFilesOnly",
          typeCheckingMode = "basic",
        },
      },
    },
  },

  ruff = {
    init_options = {
      settings = {
        lineLength = 100,
        organizeImports = true,
        lint = {
          -- EXE: shebang/executável; I001: ordenação de imports;
          -- TRY201/TRY203: raise redundante; BLE001: except Exception genérico
          ignore = { "EXE", "I001", "TRY201", "TRY203", "BLE001" },
        },
      },
    },
  },

  jsonls = {
    settings = {
      json = {
        schemas = schemas,
        validate = { enable = true },
      },
    },
  },

  yamlls = {
    settings = {
      yaml = {
        schemaStore = { enable = true },
        validate = true,
        completion = true,
        hover = true,
      },
    },
  },

  bashls = {},
  marksman = {},
  html = {},
  cssls = {},
}

-- C# só é habilitado quando o .NET SDK está instalado no sistema.
-- Arch: sudo pacman -S dotnet-sdk (depois reinicie o Neovim).
if vim.fn.executable "dotnet" == 1 then
  servers.omnisharp = {
    settings = {
      FormattingOptions = {
        EnableEditorConfigSupport = true,
        OrganizeImports = true,
      },
    },
  }
end

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
end

vim.lsp.enable(vim.tbl_keys(servers))

-- Keymaps extras por buffer, aplicados a qualquer servidor.
vim.api.nvim_create_autocmd("LspAttach", {
  desc = "Keymaps extras de LSP",
  callback = function(args)
    local buf = args.buf
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = "LSP: " .. desc })
    end

    map("n", "K", vim.lsp.buf.hover, "hover")
    map("n", "<leader>ca", vim.lsp.buf.code_action, "code action")
    map("n", "<leader>cr", vim.lsp.buf.rename, "renomear símbolo")
    map("n", "<leader>cf", function()
      vim.lsp.buf.format { async = true }
    end, "formatar buffer")

    map("n", "[d", function()
      vim.diagnostic.jump { count = -1, float = true }
    end, "diagnóstico anterior")

    map("n", "]d", function()
      vim.diagnostic.jump { count = 1, float = true }
    end, "próximo diagnóstico")

    map("n", "<leader>cd", vim.diagnostic.open_float, "diagnóstico flutuante")
  end,
})

return {
  {
    "mason-org/mason.nvim",
    lazy = false,
    opts = function()
      dofile(vim.g.base46_cache .. "mason")

      local ensure_installed = {
        -- C/C++
        "clangd",
        "clang-format",
        -- Python
        "pyright",
        "ruff",
        "debugpy",
        -- JSON / YAML / Markdown / Bash
        "json-lsp",
        "yaml-language-server",
        "bash-language-server",
        "marksman",
        -- formatadores/ferramentas
        "prettier",
        "stylua",
        "shfmt",
        "tree-sitter-cli",
        -- debug
        "codelldb",
      }

      -- C# só é instalado se o .NET SDK estiver disponível.
      if vim.fn.executable "dotnet" == 1 then
        table.insert(ensure_installed, "omnisharp")
      end

      return { ensure_installed = ensure_installed }
    end,
  },

  { "b0o/SchemaStore.nvim", lazy = false, version = false },

  {
    "neovim/nvim-lspconfig",
    event = "User FilePost",
    config = function()
      require "configs.lsp"
    end,
  },

  {
    "j-hui/fidget.nvim",
    event = "VeryLazy",
    opts = {
      progress = {
        poll_rate = 100,
        suppress_on_insert = true,
        ignore_empty_message = true,
        display = {
          done_ttl = 2,
          skip_history = true,
        },
      },
      notification = {
        filter = vim.log.levels.INFO,
        window = {
          winblend = 0,
          border = "rounded",
          align = "bottom",
          h_align = "right",
        },
      },
    },
  },
}

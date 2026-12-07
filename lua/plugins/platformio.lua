return {
  {
    "anurag3301/nvim-platformio.lua",
    lazy = false,
    dependencies = {
      { "akinsho/toggleterm.nvim" },
      "nvim-lua/plenary.nvim",
      "folke/which-key.nvim",
      "nvim-treesitter/nvim-treesitter",
      "nvim-telescope/telescope.nvim",
    },
    config = function()
      require "configs.platformio"
    end,
  },
}

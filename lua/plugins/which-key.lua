return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    preset = "classic",
    spec = {
      { "<leader>b", group = "Buffers" },
      { "<leader>e", group = "Explorer" },
      { "<leader>f", group = "Telescope" },
      { "<leader>g", group = "LSP / JJ" },
      { "<leader>h", group = "Hunk diff" },
      { "<leader>j", group = "JJ" },
      { "<leader>o", group = "Diagnostics" },
      { "<leader>s", group = "Splits" },
      { "<leader>v", group = "VCSigns" },
    },
  },
  keys = {
    {
      "<leader>?",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Show buffer keymaps",
    },
  },
}

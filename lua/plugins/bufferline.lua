return {
  "akinsho/bufferline.nvim",
  version = "*",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  opts = {
    options = {
      mode = "buffers",
      diagnostics = "nvim_lsp",
      always_show_bufferline = true,
      show_buffer_close_icons = true,
      show_close_icon = true,
      separator_style = "slant",
      offsets = {
        {
          filetype = "neo-tree",
          text = "File Explorer",
          text_align = "left",
          separator = true,
        },
      },
    },
  },
  keys = {
    { "<S-h>", "<Cmd>BufferLineCyclePrev<CR>", desc = "Previous buffer" },
    { "<S-l>", "<Cmd>BufferLineCycleNext<CR>", desc = "Next buffer" },
    { "<leader>bb", "<Cmd>BufferLinePick<CR>", desc = "Pick buffer" },
    { "<leader>bd", "<Cmd>bdelete<CR>", desc = "Delete buffer" },
    { "<leader>bn", "<Cmd>enew<CR>", desc = "New buffer" },
    { "<leader>bo", "<Cmd>BufferLineCloseOthers<CR>", desc = "Close other buffers" },
    { "<leader>bp", "<Cmd>BufferLineTogglePin<CR>", desc = "Pin/unpin buffer" },
    { "<leader>bl", "<Cmd>BufferLineMoveNext<CR>", desc = "Move buffer right" },
    { "<leader>bh", "<Cmd>BufferLineMovePrev<CR>", desc = "Move buffer left" },
  },
}

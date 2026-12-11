return {
  "carderne/pi-nvim",
  event = "VeryLazy",
  config = function()
    require("pi-nvim").setup({
      -- Automatically discover running Pi sessions.
      socket_path = nil,
      set_default_keymaps = true,
    })

    vim.keymap.set("n", "<leader>pp", "<Cmd>PiSend<CR>", { desc = "Send prompt to Pi" })
    vim.keymap.set("n", "<leader>pf", "<Cmd>PiSendFile<CR>", { desc = "Send file to Pi" })
    vim.keymap.set("v", "<leader>ps", "<Cmd>PiSendSelection<CR>", { desc = "Send selection to Pi" })
    vim.keymap.set("n", "<leader>pb", "<Cmd>PiSendBuffer<CR>", { desc = "Send buffer to Pi" })
    vim.keymap.set("n", "<leader>pi", "<Cmd>PiPing<CR>", { desc = "Ping Pi" })
    vim.keymap.set("n", "<leader>px", "<Cmd>PiSessions<CR>", { desc = "Switch Pi session" })
  end,
}

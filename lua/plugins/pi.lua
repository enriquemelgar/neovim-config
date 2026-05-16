return { 
  "pablopunk/pi.nvim",
  config = function()
    require("pi").setup({
  binary = "/opt/homebrew/bin/pi", -- or { "env", "FOO=1", "pi-wrapper" }
  provider = "local-gemma",
  model = "gemma4:e4b",
  thinking = "off", -- be careful, thinking is time-consuming, it's not a great experience if you want simplicity
  system_prompt = "You are a helpful assistant.",
  append_system_prompt = "Always respond concisely.",
  context = {
    max_bytes = 120000,
    ask = {
      surrounding_lines = 300,
    },
    selection = {
      surrounding_lines = 150,
    },
    diagnostics = {
      enabled = false,
    },
  },
  skills = true,
  extensions = true,
})
    -- Ask pi with the current buffer as context
    vim.keymap.set("n", "<leader>ai", ":PiAsk<CR>", { desc = "Ask pi" })

    -- Ask pi with visual selection as context
    vim.keymap.set("v", "<leader>ai", ":PiAskSelection<CR>", { desc = "Ask pi (selection)" })

  end
}

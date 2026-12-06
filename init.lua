vim.opt.termguicolors = true

require("config.lazy")
require("config.keymaps")
require("config.options")

require("config.lsp").setup()

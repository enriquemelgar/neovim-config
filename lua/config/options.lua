vim.opt.tabstop = 2 -- Number of spaces that a <Tab> stops
vim.opt.tabstop = 2 -- Number of spaces that a <Tab> counts for
vim.opt.shiftwidth = 2 -- Number of spaces to use for each step of (auto)indent
vim.opt.expandtab = true -- Convert tabs to spaces
vim.opt.smartindent = true
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

vim.opt.signcolumn = "yes"
vim.opt.incsearch = true
vim.opt.showmatch = true

vim.opt.autoread = true

vim.opt.smartindent = true
vim.opt.autoindent = true

vim.api.nvim_create_autocmd({
  "FocusGained",
  "BufEnter",
  "CursorHold",
  "CursorHoldI",
}, {
  command = "checktime",
})

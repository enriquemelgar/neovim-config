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
vim.opt.clipboard = "unnamedplus" -- Use the system clipboard for yanking and pasting

vim.opt.smartindent = true
vim.opt.autoindent = true

-- Re-check files when focus changes, buffers are entered, and while idle.
-- This also catches files changed by commands such as `make clean`.
vim.api.nvim_create_autocmd({
  "FocusGained",
  "BufEnter",
  "CursorHold",
  "CursorHoldI",
}, {
  command = "checktime",
})

-- The autocmds above do not fire while Neovim remains focused (for example,
-- when a terminal job runs `make clean`). Polling makes external changes
-- visible without requiring a manual focus change.
local checktime_timer = vim.uv.new_timer()
checktime_timer:start(1000, 1000, vim.schedule_wrap(function()
  if vim.v.vim_did_enter == 1 then
    vim.cmd("checktime")
  end
end))

vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    if not checktime_timer:is_closing() then
      checktime_timer:stop()
      checktime_timer:close()
    end
  end,
})

vim.keymap.set("n", "<leader>ct", "<Cmd>checktime<CR>", {
  desc = "Check for external file changes",
})

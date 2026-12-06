return {
  "NicolasGB/jj.nvim",
  config = function()
    require("jj").setup({
      terminal = {
        cursor_render_delay = 10,
      },
    })

    local cmd = require("jj.cmd")
    local map = vim.keymap.set

    map("n", "<leader>jl", cmd.log, { desc = "JJ log" })
    map("n", "<leader>js", cmd.status, { desc = "JJ status" })
    map("n", "<leader>jd", cmd.describe, { desc = "JJ describe" })
    map("n", "<leader>jn", cmd.new, { desc = "JJ new" })
    map("n", "<leader>je", cmd.edit, { desc = "JJ edit" })
    map("n", "<leader>jq", cmd.squash, { desc = "JJ squash" })
    map("n", "<leader>ju", cmd.undo, { desc = "JJ undo" })
    map("n", "<leader>jy", cmd.redo, { desc = "JJ redo" })
    map("n", "<leader>jr", cmd.rebase, { desc = "JJ rebase" })
    map("n", "<leader>ja", cmd.abandon, { desc = "JJ abandon" })
    map("n", "<leader>jf", cmd.fetch, { desc = "JJ fetch" })
    map("n", "<leader>jp", cmd.push, { desc = "JJ push" })

    -- A discoverable namespace for the most common JJ actions.
    map("n", "<leader>gl", cmd.log, { desc = "JJ log" })
    map("n", "<leader>gs", cmd.status, { desc = "JJ status" })

    local diff = require("jj.diff")
    map("n", "<leader>jv", diff.open_vdiff, { desc = "JJ vertical diff" })
    map("n", "<leader>jh", diff.open_hdiff, { desc = "JJ horizontal diff" })
  end,
}

return {
  "algmyr/vcsigns.nvim",
  dependencies = {
    "algmyr/vclib.nvim",
    "lewis6991/async.nvim",
  },
  config = function()
    require("vcsigns").setup({
      -- Compare JJ working-copy changes against the parent change.
      target_commit = 1,
    })

    local actions = require("vcsigns.actions")
    local map = vim.keymap.set
    local opts = { noremap = true, silent = true }

    map("n", "[r", function()
      actions.target_older_commit({ steps = vim.v.count1 })
    end, vim.tbl_extend("force", opts, { desc = "VCSigns: older target commit" }))

    map("n", "]r", function()
      actions.target_newer_commit({ steps = vim.v.count1 })
    end, vim.tbl_extend("force", opts, { desc = "VCSigns: newer target commit" }))

    map("n", "[c", function()
      actions.hunk_prev({ count = vim.v.count1 })
    end, vim.tbl_extend("force", opts, { desc = "VCSigns: previous hunk" }))

    map("n", "]c", function()
      actions.hunk_next({ count = vim.v.count1 })
    end, vim.tbl_extend("force", opts, { desc = "VCSigns: next hunk" }))

    map("n", "<leader>vu", actions.hunk_undo, { desc = "VCSigns: undo hunk" })
    map("v", "<leader>vu", actions.hunk_undo, { desc = "VCSigns: undo selected hunks" })
    map("n", "<leader>vd", actions.toggle_hunk_diff, { desc = "VCSigns: toggle inline diff" })
    map("n", "<leader>vv", actions.diffview, { desc = "VCSigns: side-by-side diff" })
    map("n", "<leader>vf", actions.toggle_fold, { desc = "VCSigns: toggle diff fold" })
  end,
}

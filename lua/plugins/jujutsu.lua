return {
  "julienvincent/hunk.nvim",
  cmd = { "HunkDiffView", "HunkDiffEditor" },
  config = function()
    require("hunk").setup({
      keys = {
        global = {
          quit = { "q" },
          accept = { "<leader><Cr>" },
          -- In float mode this toggles the tree open/closed; in split mode it focuses it
          focus_tree = { "<leader>ht" },
        },

        tree = {
          expand_node = { "l", "<Right>" },
          collapse_node = { "h", "<Left>" },

          open_file = { "<Cr>" },

          toggle_file = { "a" },
        },

        diff = {
          toggle_hunk = { "A" },
          toggle_line = { "a" },
          -- This is like toggle_line but it will also toggle the line on the other
          -- 'side' of the diff.
          toggle_line_pair = { "s" },

          prev_hunk = { "[h" },
          next_hunk = { "]h" },

          -- Jump between the left and right diff view
          toggle_focus = { "<Tab>" },
        },
      },

      ui = {
        tree = {
          -- Mode can be `nested`, `flat`, or `compact`
          mode = "nested",
          -- Width of the tree (or float). 0 < n <= 1 = fraction of editor width, n > 1 = columns
          width = 35,
          -- When true the file tree opens as a floating window instead of a fixed split
          use_float = false,
          float = {
            -- Height of the floating window.
            -- 0 < n <= 1 = fraction of editor height, n > 1 = lines
            height = 1.0,
            -- Border style: nil, "rounded", "single", "double", "solid", "shadow", "none",
            -- or a custom array of border characters (see nui.popup docs).
            -- nil: use value of vim.o.winborder
            border = nil,
            -- Where to place the float: "left", "right", or "center"
            -- left/right are top-aligned; center is fully centered
            position = "left",
            -- Padding inside the float border: top/right/bottom/left
            padding = { left = 1, right = 1 },
            -- Keys to close the floating tree
            close = { "<Esc>" },
          },
        },
        --- Can be either `vertical` or `horizontal`
        layout = "vertical",
        --- Show a confirmation before quitting
        confirm_before_quit = false,
      },

      icons = {
        enable_file_icons = true,

        selected = "󰡖",
        deselected = "",
        partially_selected = "󰛲",

        folder_open = "",
        folder_closed = "",

        expanded = "",
        collapsed = "",
      },
      -- Called right after each window and buffer are created.
      hooks = {
        ---@param _context { buf: number, win: number, tree: NuiTree, opts: table }
        on_tree_mount = function(_context) end,
        ---@param _context { buf: number, win: number }
        on_diff_mount = function(_context) end,
      },
   }) -- optional
  end,
}

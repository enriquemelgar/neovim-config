return {
  "0xferrous/jj-conflict.nvim",
  config = function()
    require("jj-conflict").setup({
      default_mappings = {
        next = "]x",
        prev = "[x",
        resolve = "cx",
      },
      default_commands = true,
      -- The plugin's diagnostic toggle uses the pre-Neovim 0.12 API.
      -- Keep this disabled to avoid passing a buffer number as `enable`.
      disable_diagnostics = false,
    })
  end,
}

return {
  "nvim-java/nvim-java",
  ft = { "java" },
  dependencies = {
    "JavaHello/spring-boot.nvim",
    "MunifTanjim/nui.nvim",
    "mfussenegger/nvim-dap",
  },
  config = function()
    require("java").setup({
      -- nvim-java installs a compatible JDK/JDTLS when needed.
      -- Project runtimes can be changed with :JavaSettingsChangeRuntime.
      jdk = {
        auto_install = true,
        version = "25",
      },
    })
    vim.lsp.enable("jdtls")
  end,
}

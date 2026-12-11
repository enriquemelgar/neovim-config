return -- 1. Mason to easily download and manage external CLI tools like stylua
  {
    "williamboman/mason.nvim",
    dependencies = {
      "WhoIsSethDaniel/mason-tool-installer.nvim",
    },
    config = function()
      require("mason").setup()
      require("mason-tool-installer").setup({
        ensure_installed = {
          "clangd",
          "clang-format",
          "typescript-language-server",
          "prettierd",
          "eslint_d",
          "kotlin-lsp",
          "lua-language-server",
          "tailwindcss-language-server",
          "rust-analyzer",
        },
        auto_update = false,
        run_on_start = true,
      })
    end,
  } 

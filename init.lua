vim.opt.termguicolors = true

require("config.lazy")
require("config.keymaps")
require("config.options")

vim.lsp.config("*", {
  capabilities = {
    textDocument = {
      semanticTokens = {
        multilineTokenSupport = true,
      },
    },
  },
  root_markers = { ".git" },
})

vim.lsp.config("clangd", {
  filetypes = { "c" },
})

vim.lsp.config("typescript", {
  filetypes = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
})

vim.lsp.config("tailwindcss", {
  filetypes = {
    "html",
    "css",
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
    "svelte",
  },
  root_markers = { "tailwind.config.js", "tailwind.config.ts", "postcss.config.js", "package.json" },
  settings = {
    tailwindCSS = {
      validate = true,
      lint = {
        cssConflict = "warning",
        invalidApply = "error",
        invalidScreen = "error",
        invalidVariant = "error",
        invalidConfigPath = "error",
        invalidTailwindDirective = "error",
      },
    },
  },
})

vim.lsp.enable({ "clangd", "typescript", "tailwindcss" })
vim.diagnostic.config({ virtual_text = true })

return {
  cmd = { 'tailwindcss-language-server', '--stdio' },
  filetypes = { 
    'html', 'css', 'javascript', 'javascriptreact', 
    'typescript', 'typescriptreact', 'vue', 'svelte' 
  },
  root_markers = { 'tailwind.config.js', 'tailwind.config.ts', 'postcss.config.js', 'package.json' },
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
}

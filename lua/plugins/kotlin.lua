return {
  "AlexandrosAlexiou/kotlin.nvim",
  ft = { "kotlin" },
  dependencies = {
    "williamboman/mason.nvim",
    "williamboman/mason-lspconfig.nvim",
    "stevearc/oil.nvim",
    "folke/trouble.nvim",
  },
  opts = {
    root_markers = { "settings.gradle.kts", "build.gradle.kts", "gradlew", "pom.xml", ".jj", ".git" },
    inlay_hints = {
      enabled = true,
    },
  },
}

return {
  -- Kotlin: JetBrains' official kotlin-lsp, driven by kotlin.nvim
  {
    "AlexandrosAlexiou/kotlin.nvim",
    ft = { "kotlin" },
    dependencies = {
      "mason-org/mason.nvim",
      "mason-org/mason-lspconfig.nvim",
      "stevearc/oil.nvim",
      "folke/trouble.nvim",
      "mfussenegger/nvim-dap",
    },
    opts = {
      root_markers = { "settings.gradle.kts", "settings.gradle", "gradlew", "mvnw", ".git" },
      inlay_hints = { enabled = true },
    },
  },

  -- Java: jdtls, started from ftplugin/java.lua
  { "mfussenegger/nvim-jdtls", ft = { "java" } },
}

-- Language servers are installed by Mason (see scripts/setup-nvim-deps.sh)
-- and configured with Neovim's built-in vim.lsp.config / vim.lsp.enable.
-- Java (jdtls), Kotlin (kotlin-lsp) and Rust (rust-analyzer) are started by
-- their own plugins in java.lua and rust.lua.

-- Mason package names, installed by `:MasonToolsInstall` / the setup script.
local tools = {
  "lua-language-server",
  "bash-language-server",
  "json-lsp",
  "yaml-language-server",
  "lemminx",          -- XML (pom.xml, Spring XML)
  "pyright",          -- Python
  "typescript-language-server",
  "tailwindcss-language-server",
  "jdtls",
  "kotlin-lsp",
  "java-debug-adapter",
  "java-test",
  -- Formatters and linters (format.lua)
  "stylua",
  "shfmt",
  "ktlint",
  "detekt",
  "ruff",             -- Python formatter, and its language server does the linting
  "prettierd",        -- TS/JS/CSS/HTML/JSON/YAML
  "shellcheck",       -- used by bash-language-server
  "hadolint",         -- Dockerfile linter
  -- Spring Boot: application.properties / application.yml support (spring.lua)
  "vscode-spring-boot-tools",
}

return {
  {
    "mason-org/mason.nvim",
    cmd = { "Mason", "MasonInstall", "MasonUninstall", "MasonUpdate", "MasonLog" },
    opts = {},
  },

  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    cmd = { "MasonToolsInstall", "MasonToolsInstallSync", "MasonToolsUpdate", "MasonToolsUpdateSync" },
    opts = { ensure_installed = tools, run_on_start = false },
  },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      "neovim/nvim-lspconfig",
      "saghen/blink.cmp",
    },
    config = function()
      -- Completion capabilities from blink.cmp for every server
      vim.lsp.config("*", {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })

      vim.lsp.config("lua_ls", {
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = { library = { vim.env.VIMRUNTIME }, checkThirdParty = false },
            telemetry = { enable = false },
          },
        },
      })

      vim.lsp.config("yamlls", {
        settings = { yaml = { keyOrdering = false } },
      })

      require("mason").setup()
      require("mason-lspconfig").setup({
        -- Enables every installed server, except the ones with dedicated plugins.
        automatic_enable = { exclude = { "jdtls", "kotlin_lsp", "rust_analyzer" } },
      })

      -- SQL: sqls is installed outside Mason (Mason builds it from source with
      -- Go; the setup script downloads the release binary instead).
      if vim.fn.executable("sqls") == 1 then vim.lsp.enable("sqls") end
    end,
  },

  -- Debugging (was installed before but not configured; used by kotlin.nvim and nvim-jdtls)
  { "mfussenegger/nvim-dap", lazy = true },
}

-- Format on save (conform.nvim) and lint on save (nvim-lint).
-- Tools are installed by Mason (list in lsp.lua) or rustup (rustfmt).
--
-- Turn format on save off/on: <Leader>uf (this buffer), <Leader>uF (everywhere),
-- or :FormatDisable[!] / :FormatEnable. Format by hand: <Leader>f.

return {
  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = { "ConformInfo", "FormatDisable", "FormatEnable" },
    keys = {
      {
        "<Leader>f",
        function() require("conform").format({ async = true }) end,
        mode = { "n", "x" },
        desc = "Format buffer",
      },
      {
        "<Leader>cf",
        function() require("conform").format({ formatters = { "ktlint" }, async = true }) end,
        desc = "Kotlin: fix file with ktlint",
      },
      {
        "<Leader>uf",
        function()
          vim.b.disable_autoformat = not vim.b.disable_autoformat
          vim.notify("Format on save (buffer): " .. (vim.b.disable_autoformat and "off" or "on"))
        end,
        desc = "Toggle format on save (buffer)",
      },
      {
        "<Leader>uF",
        function()
          vim.g.disable_autoformat = not vim.g.disable_autoformat
          vim.notify("Format on save (global): " .. (vim.g.disable_autoformat and "off" or "on"))
        end,
        desc = "Toggle format on save (global)",
      },
    },
    opts = {
      formatters_by_ft = {
        -- Kotlin: no external formatter. kotlin-lsp (IntelliJ's formatter, ~35 ms)
        -- formats on save; ktlint as a formatter starts a JVM (~1.5 s) and would
        -- block every save. ktlint still lints in the background, and
        -- <Leader>cf runs ktlint's own fixer on demand.
        lua = { "stylua" },
        sh = { "shfmt" },
        bash = { "shfmt" },
        zsh = { "shfmt" },
        python = { "ruff_organize_imports", "ruff_format" },
        rust = { "rustfmt" },
        javascript = { "prettierd" },
        typescript = { "prettierd" },
        javascriptreact = { "prettierd" },
        typescriptreact = { "prettierd" },
        css = { "prettierd" },
        html = { "prettierd" },
        json = { "prettierd" },
        yaml = { "prettierd" },
        -- java, sql, xml: no external formatter, the language server formats (see below)
      },
      default_format_opts = { lsp_format = "fallback" },
      format_on_save = function(bufnr)
        if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then return end
        local opts = { timeout_ms = 3000, lsp_format = "fallback" }
        -- Java buffers can have both jdtls and kotlin-lsp attached; only jdtls should format.
        local ft = vim.bo[bufnr].filetype
        if ft == "java" then opts.name = "jdtls" end
        if ft == "kotlin" then opts.name = "kotlin_lsp" end
        return opts
      end,
      formatters = {
        -- shfmt: 4-space indent like the rest of the config, unless .editorconfig says otherwise
        shfmt = { prepend_args = { "-i", "4", "-ci" } },
        -- ktlint: pass the real path so it finds the project's .editorconfig
        -- (exit code 1 just means some issues could not be fixed automatically)
        ktlint = {
          args = { "--format", "--stdin", "--log-level=none", "--stdin-path", "$FILENAME" },
          exit_codes = { 0, 1 },
        },
      },
    },
    init = function()
      vim.api.nvim_create_user_command("FormatDisable", function(args)
        if args.bang then vim.b.disable_autoformat = true else vim.g.disable_autoformat = true end
      end, { desc = "Disable format on save (! for this buffer only)", bang = true })
      vim.api.nvim_create_user_command("FormatEnable", function()
        vim.b.disable_autoformat = false
        vim.g.disable_autoformat = false
      end, { desc = "Enable format on save" })
    end,
  },

  {
    "mfussenegger/nvim-lint",
    event = { "BufReadPost", "BufNewFile", "BufWritePost" },
    config = function()
      local lint = require("lint")

      -- detekt: Mason installs it as `detekt-cli`. Use the project's detekt
      -- config when there is one (config/detekt/detekt.yml or detekt.yml).
      lint.linters.detekt = require("config.detekt_linter")
      -- ktlint: same as nvim-lint's default, plus the file path for .editorconfig
      lint.linters.ktlint.args = { "--reporter=json", "--stdin", "--log-level=none", "--stdin-path",
        function() return vim.api.nvim_buf_get_name(0) end }

      lint.linters_by_ft = {
        -- ktlint (style) runs in the background; detekt (code smells) only after saving, see below
        kotlin = { "ktlint" },
        dockerfile = { "hadolint" },
        -- Python: ruff runs as a language server. Shell: bashls runs shellcheck.
      }

      local group = vim.api.nvim_create_augroup("user_lint", { clear = true })
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufWritePost", "InsertLeave" }, {
        group = group,
        callback = function() lint.try_lint() end,
      })
      -- detekt starts a JVM each run (a few seconds), so only after saving
      vim.api.nvim_create_autocmd("BufWritePost", {
        group = group,
        pattern = { "*.kt", "*.kts" },
        callback = function() lint.try_lint("detekt") end,
      })
    end,
  },
}

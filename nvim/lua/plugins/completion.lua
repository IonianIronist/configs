-- Completion: blink.cmp (v1, stable). Same keys as the old nvim-cmp setup.
return {
  {
    "saghen/blink.cmp",
    version = "1.*", -- release builds come with the prebuilt Rust fuzzy matcher
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      { "L3MON4D3/LuaSnip", version = "v2.*", build = "make install_jsregexp" },
    },
    opts = {
      keymap = {
        preset = "none",
        ["<C-b>"] = { "scroll_documentation_up", "fallback" },
        ["<C-f>"] = { "scroll_documentation_down", "fallback" },
        ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
        ["<C-n>"] = { "select_next", "fallback" },
        ["<C-p>"] = { "select_prev", "fallback" },
        ["<Down>"] = { "select_next", "fallback" },
        ["<Up>"] = { "select_prev", "fallback" },
        ["<C-e>"] = { "hide", "fallback" },
        -- Accept the selected item (the first one is selected by default)
        ["<CR>"] = { "accept", "fallback" },
      },
      snippets = { preset = "luasnip" },
      sources = { default = { "lsp", "snippets", "path", "buffer" } },
      completion = {
        menu = {
          draw = {
            columns = vim.g.have_nerd_font
                and { { "kind_icon" }, { "label", "label_description", gap = 1 } }
              or { { "label", "label_description", gap = 1 }, { "kind" } },
          },
        },
        list = { selection = { preselect = true, auto_insert = false } },
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
      },
      -- Command line completion for `:` and `/` (replaces cmp-cmdline)
      cmdline = { enabled = true },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
  },
}

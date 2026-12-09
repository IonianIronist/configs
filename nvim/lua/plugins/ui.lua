return {
  -- Colorscheme: tokyonight moon with the custom Telescope colors. Transparent
  -- (terminal background shows through) unless vim.g.transparent_bg is off:
  -- on a light terminal, transparency leaves dark-theme text on a light background.
  {
    "folke/tokyonight.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      require("tokyonight").setup({
        transparent = vim.g.transparent_bg,
        style = "moon",
        on_highlights = function(hl, c)
          local prompt = "#2d3149"
          hl.TelescopeNormal = { bg = c.bg_dark, fg = c.fg_dark }
          hl.TelescopeBorder = { bg = c.bg_dark, fg = c.bg_dark }
          hl.TelescopePromptNormal = { bg = prompt }
          hl.TelescopePromptBorder = { bg = prompt, fg = prompt }
          hl.TelescopePromptTitle = { bg = prompt, fg = prompt }
          hl.TelescopePreviewTitle = { bg = c.bg_dark, fg = c.bg_dark }
          hl.TelescopeResultsTitle = { bg = c.bg_dark, fg = c.bg_dark }
        end,
      })
      vim.cmd.colorscheme("tokyonight")
    end,
  },

  -- File icons: only with a Nerd Font. Plugins that use them fall back to
  -- no icons when this plugin is disabled.
  {
    "nvim-tree/nvim-web-devicons",
    lazy = true,
    cond = function() return vim.g.have_nerd_font end,
  },

  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      local options = { theme = "tokyonight" }
      if not vim.g.have_nerd_font then
        options.icons_enabled = false
        -- The default separators are Nerd Font glyphs too
        options.component_separators = { left = "|", right = "|" }
        options.section_separators = { left = "", right = "" }
      end
      return { options = options }
    end,
  },

  {
    "alvarosevilla95/luatab.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
    opts = function()
      if vim.g.have_nerd_font then return {} end
      return { devicon = function() return "" end }
    end,
  },

  { "karb94/neoscroll.nvim", opts = {} },

  -- Floating terminal
  {
    "voldikss/vim-floaterm",
    init = function()
      vim.g.floaterm_keymap_toggle = "<F7>"
      vim.g.floaterm_keymap_next = "<F8>"
      vim.g.floaterm_keymap_new = "<F9>"
      vim.g.floaterm_keymap_kill = "<F10>"
    end,
  },

  -- Diagnostics list (Trouble v3 command names)
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = function()
      if vim.g.have_nerd_font then return {} end
      return {
        icons = {
          indent = { fold_open = "v ", fold_closed = "> " },
          folder_closed = "+ ",
          folder_open = "- ",
        },
      }
    end,
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle<CR>", desc = "Diagnostics (Trouble)" },
      { "<leader>xw", "<cmd>Trouble diagnostics toggle<CR>", desc = "Workspace diagnostics (Trouble)" },
      { "<leader>xd", "<cmd>Trouble diagnostics toggle filter.buf=0<CR>", desc = "Buffer diagnostics (Trouble)" },
    },
  },
}

return {
  -- Telescope
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      "nvim-lua/plenary.nvim",
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
    cmd = "Telescope",
    keys = {
      { "ff", function() require("telescope.builtin").find_files() end, desc = "Find files" },
      { "fg", function() require("telescope.builtin").live_grep() end, desc = "Live grep" },
      { "fb", function() require("telescope.builtin").buffers() end, desc = "Buffers" },
    },
    config = function()
      require("telescope").setup({})
      pcall(require("telescope").load_extension, "fzf")
    end,
  },

  -- Harpoon 2 (same keys as the old v1 setup)
  {
    "ThePrimeagen/harpoon",
    branch = "harpoon2",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function() require("harpoon"):setup() end,
    keys = function()
      local function h() return require("harpoon") end
      local keys = {
        { "<Leader>m", function() h():list():add() end, desc = "Harpoon: mark file" },
        { "<Leader>v", function() h().ui:toggle_quick_menu(h():list()) end, desc = "Harpoon: menu" },
      }
      for i, lhs in ipairs({ "<Leader>a", "<Leader>s", "<Leader>d", "<Leader>u", "<Leader>i" }) do
        table.insert(keys, { lhs, function() h():list():select(i) end, desc = "Harpoon: file " .. i })
      end
      return keys
    end,
  },

  -- File tree
  {
    "preservim/nerdtree",
    dependencies = {
      { "ryanoasis/vim-devicons", cond = function() return vim.g.have_nerd_font end },
    },
    cmd = { "NERDTree", "NERDTreeToggle", "NERDTreeFind" },
    keys = { { "<Leader>t", "<cmd>NERDTreeToggle<CR>", desc = "Toggle file tree" } },
  },

  -- Clears search highlight when you move the cursor
  { "romainl/vim-cool", event = "VeryLazy" },

  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },

  -- Git signs in the gutter
  { "airblade/vim-gitgutter", event = { "BufReadPre", "BufNewFile" } },

  -- Shows pending keymaps; new, but harmless and handy with a lot of <Leader> maps
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = function()
      return { delay = 500, icons = { mappings = vim.g.have_nerd_font } }
    end,
  },

  -- Needed by kotlin.nvim (package folders, moving files). Also a handy file editor: `-` opens the parent dir.
  {
    "stevearc/oil.nvim",
    lazy = false,
    opts = function()
      return { columns = vim.g.have_nerd_font and { "icon" } or {} }
    end,
    keys = { { "-", "<cmd>Oil<CR>", desc = "Open parent directory" } },
  },
}

-- nvim-treesitter `main` branch (the old `master` setup with configs.setup{} is frozen).
-- Parsers are compiled with the tree-sitter CLI, installed by scripts/setup-nvim-deps.sh.
local parsers = require("config.parsers")

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install(parsers)

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(args)
          if not pcall(vim.treesitter.start, args.buf) then return end
          -- Treesitter indent, except Python (as before)
          if vim.bo[args.buf].filetype ~= "python" then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    init = function() vim.g.no_plugin_maps = true end,
    config = function()
      require("nvim-treesitter-textobjects").setup({ move = { set_jumps = true } })
      local move = require("nvim-treesitter-textobjects.move")
      local function map(lhs, fn, query, desc)
        vim.keymap.set({ "n", "x", "o" }, lhs, function() move[fn](query, "textobjects") end, { desc = desc })
      end
      map("]m", "goto_next_start", "@function.outer", "Next function start")
      map("]]", "goto_next_start", "@class.outer", "Next class start")
      map("]M", "goto_next_end", "@function.outer", "Next function end")
      map("][", "goto_next_end", "@class.outer", "Next class end")
      map("[m", "goto_previous_start", "@function.outer", "Previous function start")
      map("[[", "goto_previous_start", "@class.outer", "Previous class start")
      map("[M", "goto_previous_end", "@function.outer", "Previous function end")
      map("[]", "goto_previous_end", "@class.outer", "Previous class end")
    end,
  },
}

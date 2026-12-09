-- Rust: rustaceanvim (successor of the archived rust-tools.nvim).
-- It starts rust-analyzer itself; rust-analyzer comes from rustup
-- (installed by scripts/setup-nvim-deps.sh), not from Mason.
return {
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false, -- the plugin is lazy by itself (filetype plugin)
  },
}

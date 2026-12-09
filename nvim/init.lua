-- Neovim config for the Kotlin/Java dev environment.
-- Ported from the old Packer-based init.lua; see README.md for what changed.

-- Machine-specific switches. Both default to "off" inside WSL, where the
-- Windows terminal may have no Nerd Font and a light color scheme.
-- Override in your shell, e.g. `export NVIM_NERD_FONT=1` / `NVIM_TRANSPARENT=0`.
local in_wsl = vim.fn.has("wsl") == 1
local function flag(name, default)
  local v = vim.env[name]
  if v == nil or v == "" then return default end
  return v == "1" or v == "true"
end
vim.g.have_nerd_font = flag("NVIM_NERD_FONT", not in_wsl) -- icons need a Nerd Font in the terminal
vim.g.transparent_bg = flag("NVIM_TRANSPARENT", not in_wsl) -- use the terminal's background

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")

-- Neovim config for the Kotlin/Java dev environment.
-- Ported from the old Packer-based init.lua; see README.md for what changed.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.keymaps")
require("config.autocmds")
require("config.lazy")

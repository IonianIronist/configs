local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.termguicolors = true
opt.expandtab = true
opt.shiftwidth = 4
opt.tabstop = 4
opt.wildmenu = true
opt.ruler = true
opt.cursorline = true
opt.wrap = false
opt.showcmd = true
opt.background = "dark"
opt.scrolloff = 10
opt.mouse = "a"
opt.completeopt = { "menu", "menuone", "noselect" }
opt.signcolumn = "yes"

-- Project-local .nvim.lua / .exrc files. Neovim asks before trusting a new one
-- (:trust), so the old `secure = false` is no longer needed.
opt.exrc = true

-- Clipboard: the container has no X/Wayland clipboard, so use OSC 52.
-- The terminal (Windows Terminal, WezTerm, ...) puts yanks on the host
-- clipboard. Pasting from the host uses the terminal's own paste (Ctrl+Shift+V).
opt.clipboard = "unnamedplus"
if not vim.env.DISPLAY and not vim.env.WAYLAND_DISPLAY then
  local osc52 = require("vim.ui.clipboard.osc52")
  -- Paste through OSC 52 is not supported by most terminals; reuse the last
  -- yank instead of hanging while waiting for a reply.
  local function paste()
    return { vim.fn.split(vim.fn.getreg(""), "\n"), vim.fn.getregtype("") }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

vim.diagnostic.config({
  severity_sort = true,
  float = { border = "rounded", source = true },
  virtual_text = true,
})

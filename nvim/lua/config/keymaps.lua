-- Plugin-independent keymaps. Plugin keymaps live next to their plugin spec.
local map = vim.keymap.set

-- Window movement
map("n", "<Leader>h", "<C-w><C-h>", { desc = "Window left" })
map("n", "<Leader>j", "<C-w><C-j>", { desc = "Window down" })
map("n", "<Leader>k", "<C-w><C-k>", { desc = "Window up" })
map("n", "<Leader>l", "<C-w><C-l>", { desc = "Window right" })

-- Tab movement
map("n", "tn", "<cmd>tabnew<CR>", { desc = "New tab" })
map("n", "th", "<cmd>tabprev<CR>", { desc = "Previous tab" })
map("n", "tl", "<cmd>tabnext<CR>", { desc = "Next tab" })

-- Fast escape
map("i", "ii", "<Esc>")

-- Insert mode panic save
map("i", "<C-s>", "<Esc><cmd>w<CR>", { desc = "Save" })

-- Diagnostics
map("n", "<Leader>e", vim.diagnostic.open_float, { desc = "Show diagnostic" })
map("n", "[d", function() vim.diagnostic.jump({ count = -1, float = true }) end, { desc = "Previous diagnostic" })
map("n", "]d", function() vim.diagnostic.jump({ count = 1, float = true }) end, { desc = "Next diagnostic" })
map("n", "<Leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })

-- Macro @q: replace the quotes (") with backticks (`) and wrap in curly braces
vim.fn.setreg("q", "i{\27ls`\27$xxa`}\27")

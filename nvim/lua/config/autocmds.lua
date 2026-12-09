local au = vim.api.nvim_create_autocmd
local group = vim.api.nvim_create_augroup("user_config", { clear = true })

-- Flash yanked text
au("TextYankPost", {
  group = group,
  callback = function() vim.hl.on_yank({ on_visual = false }) end,
})

-- Reopen files where you left off
au("BufReadPost", {
  group = group,
  callback = function(args)
    if vim.bo[args.buf].filetype:match("commit") then return end
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- LSP keymaps, set for any buffer a language server attaches to
au("LspAttach", {
  group = group,
  callback = function(args)
    local buf = args.buf
    local function map(lhs, rhs, desc)
      vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, desc = desc })
    end
    map("gD", vim.lsp.buf.declaration, "Go to declaration")
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("K", vim.lsp.buf.hover, "Hover")
    map("gi", vim.lsp.buf.implementation, "Go to implementation")
    map("<C-k>", vim.lsp.buf.signature_help, "Signature help")
    map("<Leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
    map("<Leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
    map("<Leader>wl", function() print(vim.inspect(vim.lsp.buf.list_workspace_folders())) end, "List workspace folders")
    map("<Leader>D", vim.lsp.buf.type_definition, "Type definition")
    map("<Leader>rn", vim.lsp.buf.rename, "Rename")
    map("<Leader>ca", vim.lsp.buf.code_action, "Code action")
    map("gr", vim.lsp.buf.references, "References")
    -- <Leader>f (format) lives in lua/plugins/format.lua (conform.nvim)

    -- Native inlay hints (replaces lsp-inlayhints.nvim)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      vim.lsp.inlay_hint.enable(true, { bufnr = buf })
    end
  end,
})

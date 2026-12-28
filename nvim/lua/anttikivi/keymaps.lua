-- Manage the argument list. Escape the name as `%` would be used as a pattern,
-- and names like `[slug].astro` would match other files.
vim.keymap.set("n", "<leader>aa", function()
    vim.cmd("argadd " .. vim.fn.fnameescape(vim.fn.expand("%")))
end, { desc = "Add file to argument list" })
vim.keymap.set("n", "<leader>aD", function()
    vim.cmd("argdelete " .. vim.fn.fnameescape(vim.fn.expand("%")))
end, { desc = "Delete file from argument list" })

vim.cmd([[
nnoremap <leader>al <cmd>args<cr>

" Really quick keymaps for jumping between arguments!
nnoremap <leader>1 <cmd>argument 1<cr>
nnoremap <leader>2 <cmd>argument 2<cr>
nnoremap <leader>3 <cmd>argument 3<cr>
nnoremap <leader>4 <cmd>argument 4<cr>
nnoremap <leader>5 <cmd>argument 5<cr>
nnoremap <leader>6 <cmd>argument 6<cr>
nnoremap <leader>7 <cmd>argument 7<cr>
nnoremap <leader>8 <cmd>argument 8<cr>
nnoremap <leader>9 <cmd>argument 9<cr>

" Take line wrapping into account when moving up and down. This is not mapped for
" operators as `gj` and `gk` would make, for example, `dj` characterwise.
nnoremap <silent> <expr> j v:count == 0 ? 'gj' : 'j'
xnoremap <silent> <expr> j v:count == 0 ? 'gj' : 'j'

nnoremap <silent> <expr> k v:count == 0 ? 'gk' : 'k'
xnoremap <silent> <expr> k v:count == 0 ? 'gk' : 'k'

" Keep selection after indenting.
xnoremap < <gv
xnoremap > >gv

" Delete without yanking.
nnoremap <leader>d "_d
xnoremap <leader>d "_d
]])

-- Open parent directory from any buffer.
vim.keymap.set("n", "-", "<Plug>(nvim-dir-up)")

-- Clear highlights on search and stop snippets.
vim.keymap.set({ "i", "n", "s" }, "<esc>", function()
    vim.cmd("noh")
    vim.snippet.stop()
    return "<esc>"
end, { expr = true, desc = "Clear highlights and stop snippet" })

-- Toggles
vim.keymap.set("n", "<leader>uh", function()
    -- TODO: This applies to the current buffer, should it be for all?
    local state = vim.lsp.inlay_hint.is_enabled({ bufnr = 0 })
    vim.lsp.inlay_hint.enable(not state, { bufnr = 0 })
    if state then
        vim.notify("Disabled inlay hints", vim.log.levels.INFO)
    else
        vim.notify("Enabled inlay hints", vim.log.levels.INFO)
    end
end)

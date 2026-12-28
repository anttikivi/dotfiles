vim.api.nvim_create_augroup("highlight_yank", { clear = true })
vim.api.nvim_create_autocmd("TextYankPost", {
    group = "highlight_yank",
    callback = function()
        vim.hl.hl_op()
    end,
})

vim.api.nvim_create_augroup("pack_changed", { clear = true })
vim.api.nvim_create_autocmd("PackChanged", {
    group = "pack_changed",
    callback = function(ev)
        if ev.data.spec.name == "nvim-treesitter" and ev.data.kind == "update" and ev.data.active then
            vim.cmd("TSUpdate")
        end
    end,
})

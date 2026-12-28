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
        if ev.data.kind ~= "update" or not ev.data.active then
            return
        end

        if ev.data.spec.name == "mason.nvim" then
            vim.cmd("MasonUpdate")
        elseif ev.data.spec.name == "nvim-treesitter" then
            vim.cmd("TSUpdate")
        end
    end,
})

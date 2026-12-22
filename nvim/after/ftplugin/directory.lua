vim.keymap.set("n", "<leader>r", function()
    local old = vim.api.nvim_get_current_line()
    local new = vim.fn.input("Rename: ", old)

    if new ~= "" and new ~= old then
        vim.lsp.util.rename(old, new, { overwrite = false })
        vim.cmd.edit()
    end
end, { buffer = true, desc = "Rename file" })

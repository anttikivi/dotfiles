local buf = vim.api.nvim_get_current_buf()

-- Refresh the listing after `:!` commands.
local group = vim.api.nvim_create_augroup("anttikivi.dir.reload", { clear = false })
vim.api.nvim_clear_autocmds({ group = group, buffer = buf })
vim.api.nvim_create_autocmd("ShellCmdPost", {
    group = group,
    buffer = buf,
    nested = true,
    desc = "Reload directory listing",
    callback = function()
        vim.cmd.edit()
    end,
})

-- Prefill the command so that <CR> confirms it. This deletes permanently if
-- `trash` is not available, which is usually the case on Linux.
local has_trash = vim.fn.executable("trash") == 1
vim.keymap.set("n", "D", function()
    local name = vim.api.nvim_get_current_line()
    if name == "" then
        return ""
    end
    local cmd = has_trash and "trash" or (name:sub(-1) == "/" and "rm -r" or "rm")
    -- With a trailing slash, a link to a directory would resolve to its target.
    return (":!%s %s"):format(cmd, vim.fn.shellescape((name:gsub("/$", "")), true))
end, { buffer = true, expr = true, desc = "Delete file" })

vim.keymap.set("n", "<leader>r", function()
    local old = vim.api.nvim_get_current_line()
    local new = vim.fn.input("Rename: ", old)

    if new ~= "" and new ~= old then
        local dir = vim.api.nvim_buf_get_name(0)
        local function abspath(name)
            return vim.fs.normalize(vim.fs.abspath(name, { cwd = dir, plain = true }), { plain = true })
        end
        require("anttikivi.lsp").rename_file(abspath(old), abspath(new))
        vim.cmd.edit()
    end
end, { buffer = true, desc = "Rename file" })

local buf = vim.api.nvim_get_current_buf()

-- Refresh the listing after `:!` commands.
local group = vim.api.nvim_create_augroup("anttikivi.dir.reload", { clear = false })
vim.api.nvim_clear_autocmds({ group = group, buf = buf })
vim.api.nvim_create_autocmd("ShellCmdPost", {
    group = group,
    buf = buf,
    nested = true,
    desc = "Reload directory listing",
    callback = function()
        vim.cmd.edit()
    end,
})

-- Prefill the command so that <CR> confirms it.
vim.keymap.set("n", "D", function()
    local name = vim.api.nvim_get_current_line()
    if name == "" then
        return ""
    end
    -- With a trailing slash, a link to a directory would resolve to its target.
    -- The "./" is for names that start with "-".
    return ":!trash " .. vim.fn.shellescape("./" .. name:gsub("/$", ""), true)
end, { buf = buf, expr = true, replace_keycodes = false, desc = "Delete file" })

vim.keymap.set("n", "<leader>r", function()
    local old = vim.api.nvim_get_current_line()
    if old == "" then
        return
    end
    local new = vim.fn.input("Rename: ", old)

    if new ~= "" and new ~= old then
        local dir = vim.api.nvim_buf_get_name(0)
        local function abspath(name)
            return vim.fs.normalize(vim.fs.abspath(name, { cwd = dir, plain = true }), { plain = true })
        end
        require("anttikivi.lsp").rename_file(abspath(old), abspath(new))
        vim.cmd.edit()
    end
end, { buf = buf, desc = "Rename file" })

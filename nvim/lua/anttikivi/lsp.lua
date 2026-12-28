local M = {}

---Check whether a language server wants to know about renaming the given path.
---@param client vim.lsp.Client
---@param operation "willRename" | "didRename"
---@param path string
---@param is_dir boolean
---@return boolean
local function wants_rename(client, operation, path, is_dir)
    local filters = vim.tbl_get(client.server_capabilities, "workspace", "fileOperations", operation, "filters")
    for _, filter in ipairs(filters or {}) do
        local pattern = filter.pattern
        local glob, subject = pattern.glob, path
        if pattern.options and pattern.options.ignoreCase then
            glob, subject = glob:lower(), subject:lower()
        end
        if
            (not filter.scheme or filter.scheme == "file")
            and (not pattern.matches or pattern.matches == (is_dir and "folder" or "file"))
            and vim.glob.to_lpeg(glob):match(subject)
        then
            return true
        end
    end
    return false
end

---Rename a file or a directory and let the language servers update the references to it, for example imports. Unsaved
---changes in the renamed files are saved, but the buffers with updated references are not.
---@param old string absolute path
---@param new string absolute path
function M.rename_file(old, new)
    if vim.uv.fs_lstat(new) then
        vim.notify(new .. " already exists", vim.log.levels.ERROR)
        return
    end

    local is_dir = vim.fn.isdirectory(old) == 1
    local params = {
        files = { { oldUri = vim.uri_from_fname(old), newUri = vim.uri_from_fname(new) } },
    }

    for _, client in ipairs(vim.lsp.get_clients()) do
        if wants_rename(client, "willRename", old, is_dir) then
            local res, err = client:request_sync("workspace/willRenameFiles", params, 5000)
            if res and res.result then
                vim.lsp.util.apply_workspace_edit(res.result, client.offset_encoding)
            elseif err or (res and res.err) then
                local msg = err or res.err.message
                vim.notify(client.name .. ": updating references failed: " .. msg, vim.log.levels.WARN)
            end
        end
    end

    local ok, err = pcall(function()
        local stat = vim.uv.fs_lstat(old)
        if stat and stat.type == "link" then
            -- `vim.lsp.util.rename` would move the target of the link instead.
            vim.fn.mkdir(vim.fs.dirname(new), "p")
            assert(vim.uv.fs_rename(old, new))
        else
            vim.lsp.util.rename(old, new, { overwrite = false })
        end
    end)
    if not ok then
        vim.notify("Rename: " .. tostring(err), vim.log.levels.ERROR)
    end
    if not vim.uv.fs_lstat(new) then
        return
    end

    for _, client in ipairs(vim.lsp.get_clients()) do
        if wants_rename(client, "didRename", old, is_dir) then
            client:notify("workspace/didRenameFiles", params)
        end
    end
end

function M.init()
    -- Neovim does not advertise these as it does not send them by itself. See `M.rename_file`.
    vim.lsp.config("*", {
        capabilities = {
            workspace = {
                fileOperations = { willRename = true, didRename = true },
            },
        },
    })

    vim.lsp.enable({
        "ansiblels",
        "astro",
        "basedpyright",
        "bashls",
        "clangd",
        "cmake",
        "cssls",
        "gh_actions_ls",
        "gopls",
        "html",
        "intelephense",
        "lua_ls",
        "mesonlsp",
        "ruff",
        "rust_analyzer",
        "tofu_ls",
        "tsc",
        "vimls",
        "zls",
    })

    vim.lsp.inlay_hint.enable()

    -- See `:help lsp-defaults` for the default mappings.
    vim.keymap.set("n", "grd", vim.lsp.buf.definition, { desc = "vim.lsp.buf.definition()" })

    require("lazydev").setup({
        library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
    })
end

return M

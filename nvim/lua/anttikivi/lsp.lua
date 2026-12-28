local formatter = require("anttikivi.formatter")

local M = {}

---@class anttikivi.lsp.Filter: vim.lsp.get_clients.Filter
---@field filter? fun(client: vim.lsp.Client): boolean

---@type string[]
M.servers = {
    "ansiblels",
    "astro",
    "basedpyright",
    "clangd",
    "cmake",
    "gh_actions_ls",
    "gopls",
    "lua_ls",
    "mesonlsp",
    "ruff",
    "rust_analyzer",
    "vimls",
    "zls",
}

---@param filter? anttikivi.lsp.Filter
---@return vim.lsp.Client[]
function M.get_lsp_clients(filter)
    local clients = vim.lsp.get_clients(filter)
    return filter and filter.filter and vim.tbl_filter(filter.filter, clients) or clients
end

---Register a function to be run with an autocommand when a language server
---attaches to a buffer.
---@param fn fun(client: vim.lsp.Client, buf: integer)
---@param name? string
function M.on_attach(fn, name)
    return vim.api.nvim_create_autocmd("LspAttach", {
        callback = function(args)
            local buffer = args.buf ---@type integer
            local client = vim.lsp.get_client_by_id(args.data.client_id)
            if client and (not name or client.name == name) then
                fn(client, buffer)
            end
        end,
    })
end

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

---Rename a file or a directory and let the language servers update the
---references to it, for example imports. The updated buffers are not saved.
---@param old string absolute path
---@param new string absolute path
function M.rename_file(old, new)
    -- Check this before the servers edit anything.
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
    -- Neovim does not advertise these as it does not send them by itself. See
    -- `M.rename_file`.
    vim.lsp.config("*", {
        capabilities = {
            workspace = {
                fileOperations = { willRename = true, didRename = true },
            },
        },
    })

    vim.lsp.enable(M.servers)
    vim.lsp.enable("tsc")

    M.on_attach(function(_, buf)
        -- "gra": vim.lsp.buf.code_action()
        -- "gri": vim.lsp.buf.implementation()
        -- "grn": vim.lsp.buf.rename()
        -- "grr": vim.lsp.buf.references()
        -- "grt": vim.lsp.buf.type_definition()
        -- "grx": vim.lsp.codelens.run()
        -- "gO": vim.lsp.buf.document_symbol()
        -- CTRL-S: vim.lsp.buf.signature_help()
        vim.keymap.set("n", "grd", vim.lsp.buf.definition, { buffer = buf })
        vim.keymap.set("n", "gra", FzfLua.lsp_code_actions, { buffer = buf })
    end)

    M.on_attach(function(client, buf)
        if client:supports_method("textDocument/inlayHint") then
            vim.lsp.inlay_hint.enable(true, { bufnr = buf })
        end
    end)

    M.on_attach(function(client, buffer)
        if client:supports_method("textDocument/completion") then
            vim.lsp.completion.enable(true, client.id, buffer, { autotrigger = true })
        end
    end)

    formatter.register({
        name = "LSP",
        primary = true,
        priority = 1,
        format = function(buf)
            vim.lsp.buf.format({ timeout_ms = formatter.formatting_timeout_ms, bufnr = buf })
        end,
        sources = function(buf)
            local clients = M.get_lsp_clients({ bufnr = buf })
            ---@param client vim.lsp.Client
            local ret = vim.tbl_filter(function(client)
                return client:supports_method("textDocument/formatting")
                    or client:supports_method("textDocument/rangeFormatting")
            end, clients)
            ---@param client vim.lsp.Client
            return vim.tbl_map(function(client)
                return client.name
            end, ret)
        end,
    })

    require("lazydev").setup({
        library = {
            { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        },
    })
end

return M

local conform = require("conform")

local timeout_ms = 3000

---@param buf integer
local function organize_zig_imports(buf)
    local params = {
        textDocument = vim.lsp.util.make_text_document_params(buf),
        range = {
            start = { line = 0, character = 0 },
            ["end"] = { line = 0, character = 0 },
        },
        context = { diagnostics = {}, only = { "source.organizeImports" } },
    }

    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf, name = "zls" })) do
        local response, err = client:request_sync("textDocument/codeAction", params, timeout_ms, buf)
        if not response or response.err then
            local msg = response and response.err.message or err
            vim.notify("Organizing Zig imports failed: " .. msg, vim.log.levels.ERROR)
        else
            for _, action in ipairs(response.result or {}) do
                if action.edit then
                    vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
                end
            end
        end
    end
end

-- Prettier is used only in the projects that have a config for it.
local web = { "prettier", "oxfmt", stop_after_first = true }

-- The language servers for these reformat the whole file in their own style, so only do it with `:Format`.
local manual = { lsp_format = "never" }

conform.setup({
    default_format_opts = {
        timeout_ms = timeout_ms,
        lsp_format = "fallback",
    },
    -- Set `vim.g.autoformat` or `vim.b.autoformat` to false to disable this.
    format_on_save = function(buf)
        local enabled = vim.b[buf].autoformat
        if enabled == nil then
            enabled = vim.g.autoformat ~= false
        end
        if not enabled then
            return
        end

        if vim.bo[buf].filetype == "zig" then
            organize_zig_imports(buf)
        end
        return {}
    end,
    formatters_by_ft = {
        astro = { "prettier" },
        bash = { "shfmt" },
        c = { "clang-format" },
        cmake = { "cmake_format" },
        cpp = { "clang-format" },
        css = web,
        go = { "goimports", "gofumpt" },
        html = manual,
        javascript = web,
        javascriptreact = web,
        json = web,
        jsonc = web,
        less = manual,
        lua = { "stylua" },
        markdown = web,
        meson = { "meson" },
        opentofu = { "tofu_fmt" },
        ["opentofu-vars"] = { "tofu_fmt" },
        php = manual,
        scss = manual,
        sh = { "shfmt" },
        toml = { "taplo" },
        typescript = web,
        typescriptreact = web,
        yaml = web,
        ["yaml.ansible"] = web,
        zig = { "zigfmt" },
    },
    formatters = {
        ["clang-format"] = {
            prepend_args = { "--fallback-style=none" },
        },
        cmake_format = {
            cwd = require("conform.util").root_file({
                ".cmake-format.json",
                ".cmake-format.py",
                ".cmake-format.yaml",
                "cmake-format.json",
                "cmake-format.py",
                "cmake-format.yaml",
            }),
            append_args = function(self, ctx)
                return self.cwd(self, ctx) and {} or { "--line-width", "100", "--tab-size", "4" }
            end,
        },
        oxfmt = {
            append_args = function(self, ctx)
                return self.cwd(self, ctx) and {} or { "--config", vim.fn.stdpath("config") .. "/oxfmtrc.json" }
            end,
        },
        prettier = { require_cwd = true },
    },
})

---@param args vim.api.keyset.create_user_command.command_args
local function format(args)
    local range
    if args.range > 0 then
        local last = vim.api.nvim_buf_get_lines(0, args.line2 - 1, args.line2, true)[1]
        range = { start = { args.line1, 0 }, ["end"] = { args.line2, #last } }
    end
    conform.format({ lsp_format = "fallback", range = range })
end

vim.api.nvim_create_user_command("Format", format, { range = true, desc = "Format selection or buffer" })
vim.api.nvim_create_user_command("Fmt", format, { range = true, desc = "Format selection or buffer" })

function _G.formatexpr()
    if vim.api.nvim_get_mode().mode:match("^[iR]") then
        return 1
    end
    local formatters, lsp = conform.list_formatters_to_run(0)
    if #formatters == 0 and not lsp then
        return 1
    end

    return conform.formatexpr()
end

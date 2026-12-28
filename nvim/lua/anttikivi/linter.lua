local ak = require("anttikivi")
local lint = require("lint")

---@class anttikivi.Linter : lint.Linter
---@field name string?
---@field cmd (string|fun():string)?
---@field parser (lint.Parser | lint.parse)?
---@field condition function?
---@field prepend_args? (string|fun():string)[]

---Find the ESLint installed in the project of a file. It might be in a parent
---directory, for example in monorepos.
---@param dirname string
---@return string?
local function find_eslint(dirname)
    return vim.fs.find("node_modules/.bin/eslint", { path = dirname, upward = true })[1]
end

---Find the closest Selene config for a file.
---@param dirname string
---@return string?
local function find_selene_config(dirname)
    return vim.fs.find("selene.toml", { path = dirname, upward = true })[1]
end

---@type table<string, anttikivi.Linter>
local linters = {
    eslint = {
        cmd = function()
            return find_eslint(vim.fs.dirname(vim.api.nvim_buf_get_name(0))) or "eslint"
        end,
        ---@param ctx { dirname: string }
        ---@return boolean
        condition = function(ctx)
            return find_eslint(ctx.dirname) ~= nil
        end,
    },
    selene = {
        args = {
            "--config",
            function()
                return find_selene_config(vim.fs.dirname(vim.api.nvim_buf_get_name(0))) --[[@as string]]
            end,
            "--display-style",
            "json",
            "-",
        },
        ---@param ctx { dirname: string }
        ---@return boolean
        condition = function(ctx)
            return find_selene_config(ctx.dirname) ~= nil
        end,
    },
    yamllint = {
        ---@param ctx { filename: string }?
        ---@return boolean
        condition = function(ctx)
            return ctx ~= nil and ctx.filename:find("%.github[/\\]workflows[/\\]") == nil
        end,
    },
}

for name, linter in pairs(linters) do
    if type(linter) == "table" and type(lint.linters[name]) == "table" then
        lint.linters[name] = vim.tbl_deep_extend("force", lint.linters[name] --[[@as table]], linter)
        if type(linter.prepend_args) == "table" then
            lint.linters[name].args = lint.linters[name].args or {}

            vim.list_extend(lint.linters[name].args, linter.prepend_args)
        end
    else
        lint.linters[name] = linter
    end
end

lint.linters_by_ft = {
    astro = { "eslint" },
    -- c = { "clangtidy" },
    -- cpp = { "clangtidy" },
    go = { "golangcilint" },
    javascript = { "oxlint", "eslint" },
    lua = { "selene" },
    opentofu = { "tofu" },
    ["opentofu-vars"] = { "tofu" },
    typescript = { "oxlint", "eslint" },
    yaml = { "yamllint" },
    ["yaml.ansible"] = { "ansible_lint" },
}

local function try_lint()
    local names = lint._resolve_linter_by_ft(vim.bo.filetype)

    if #names == 0 then
        vim.list_extend(names, lint.linters_by_ft["_"] or {})
    end
    vim.list_extend(names, lint.linters_by_ft["*"] or {})

    local ctx = { filename = vim.api.nvim_buf_get_name(0) }
    ctx.dirname = vim.fn.fnamemodify(ctx.filename, ":h")
    names = vim.tbl_filter(function(name)
        local linter = lint.linters[name] --[[@as anttikivi.Linter]]
        if not linter then
            vim.notify("Linter not found: " .. name, vim.log.levels.WARN)
        end

        return linter and not (type(linter) == "table" and linter.condition and not linter.condition(ctx))
    end, names)

    if #names > 0 then
        lint.try_lint(names)
    end
end

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
    callback = ak.debounce(100, try_lint),
})

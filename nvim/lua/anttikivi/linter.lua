local lint = require("lint")

---Find the closest file with one of the given names for the current buffer.
---@param names string|string[]
---@return string?
local function find(names)
    return vim.fs.find(names, { path = vim.fs.dirname(vim.api.nvim_buf_get_name(0)), upward = true })[1]
end

local function find_eslint()
    return find("node_modules/.bin/eslint")
end

local function find_selene_config()
    return find("selene.toml")
end

local function find_yamllint_config()
    return find({ ".yamllint", ".yamllint.yaml", ".yamllint.yml" })
end

---@diagnostic disable-next-line: assign-type-mismatch
lint.linters.eslint.cmd = find_eslint
lint.linters.selene.args = { "--config", find_selene_config, "--display-style", "json", "-" }
lint.linters.yamllint.args = { "--config-file", find_yamllint_config, "--format", "parsable", "-" }

---Linters that run only if their condition returns a value.
---@type table<string, fun(): any>
local conditions = {
    eslint = find_eslint,
    selene = find_selene_config,
    yamllint = function()
        return not vim.api.nvim_buf_get_name(0):find("/.github/workflows/", 1, true) and find_yamllint_config()
    end,
}

lint.linters_by_ft = {
    astro = { "eslint" },
    go = { "golangcilint" },
    javascript = { "oxlint", "eslint" },
    javascriptreact = { "oxlint", "eslint" },
    lua = { "selene" },
    opentofu = { "tofu" },
    ["opentofu-vars"] = { "tofu" },
    typescript = { "oxlint", "eslint" },
    typescriptreact = { "oxlint", "eslint" },
    yaml = { "yamllint" },
    ["yaml.ansible"] = {},
}

vim.api.nvim_create_autocmd({ "BufWritePost", "BufReadPost", "InsertLeave" }, {
    group = vim.api.nvim_create_augroup("nvim-lint", { clear = true }),
    callback = function(ev)
        -- The file type is not set yet on `BufReadPost`.
        vim.schedule(function()
            if not vim.api.nvim_buf_is_valid(ev.buf) then
                return
            end
            vim.api.nvim_buf_call(ev.buf, function()
                lint.try_lint(nil, {
                    filter = function(linter)
                        if ev.event == "InsertLeave" and not linter.stdin then
                            return false
                        end
                        local condition = conditions[linter.name]
                        return not condition or condition() and true or false
                    end,
                })
            end)
        end)
    end,
})

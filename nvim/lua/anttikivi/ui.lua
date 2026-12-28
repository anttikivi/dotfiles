local M = {}

local ns = vim.api.nvim_create_namespace("anttikivi.dir.icons")
local git_ns = vim.api.nvim_create_namespace("anttikivi.dir.git")

--- Entries that are never shown in `dir.lua` listings.
local hidden_entries = { [".DS_Store"] = true }

---@param buf integer
local function hide_dir_entries(buf)
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, true)
    for i = #lines, 1, -1 do
        if hidden_entries[lines[i]] then
            vim.api.nvim_buf_set_lines(buf, i - 1, i, true, {})
        end
    end
end

--- Show an icon before each entry in a `dir.lua` listing. The icons are inline virtual text as the lines themselves
--- must stay plain entry names.
---@param buf integer
local function add_dir_icons(buf)
    local icons = require("mini.icons")

    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)

    for i, name in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, true)) do
        if name ~= "" then
            local category = name:sub(-1) == "/" and "directory" or "file"
            local icon, hl = icons.get(category, name)
            vim.api.nvim_buf_set_extmark(buf, ns, i - 1, 0, {
                virt_text = { { icon .. " ", hl } },
                virt_text_pos = "inline",
                hl_mode = "combine",
            })
        end
    end
end

--- Run Git and call `fn` with its output if it succeeds.
---@param dir string
---@param args string[]
---@param fn fun(stdout: string)
local function git(dir, args, fn)
    local cmd = vim.list_extend({ "git", "--no-optional-locks", "-C", dir }, args)
    pcall(vim.system, cmd, {}, function(out)
        if out.code == 0 then
            vim.schedule(function()
                fn(out.stdout)
            end)
        end
    end)
end

--- Parse the output of `git status --porcelain=v1 -z` to the statuses of the entries directly in a directory. The paths
--- in the output are relative to the root of the repository.
---@param stdout string
---@param prefix string path from the root of the repository to the directory
---@return table<string, string> statuses by name; "" means changes inside a directory
---@return boolean untracked whether the directory itself is untracked
local function parse_git_status(stdout, prefix)
    local statuses = {}
    local records = vim.split(stdout, "\0", { plain = true, trimempty = true })
    local i = 1
    while i <= #records do
        local status, path = records[i]:sub(1, 2), records[i]:sub(4)
        i = i + (status:find("[RC]") and 2 or 1)

        if status == "??" and path:sub(-1) == "/" and vim.startswith(prefix, path) then
            return {}, true
        end
        if vim.startswith(path, prefix) then
            local name, rest = path:sub(#prefix + 1):match("^([^/]+)/?(.*)$")
            if name and rest == "" then
                statuses[name] = status
            elseif name then
                statuses[name] = statuses[name] or ""
            end
        end
    end
    return statuses, false
end

---@param status string
---@return string text
---@return string hl
local function git_status_sign(status)
    if status == "" then
        return " •", "Changed"
    end
    -- A sign can only have one color, so use the one for staged changes only if
    -- there is nothing left to stage.
    local staged = status:sub(2, 2) == " "
    return status, staged and "Added" or "Removed"
end

--- Show the Git status of each entry in a `dir.lua` listing in the sign column.
---@param buf integer
local function update_dir_git_status(buf)
    local dir = vim.api.nvim_buf_get_name(buf)
    -- For example, zip files also use `dir.lua` listings.
    if vim.fn.isdirectory(dir) == 0 then
        return
    end

    local gen = (vim.b[buf].dir_git_gen or 0) + 1
    vim.b[buf].dir_git_gen = gen

    -- Whether the listing is gone or there is a newer update.
    local function is_stale()
        return not vim.api.nvim_buf_is_valid(buf) or vim.b[buf].dir_git_gen ~= gen
    end

    git(dir, { "rev-parse", "--show-prefix" }, function(prefix)
        if is_stale() then
            return
        end

        prefix = prefix:gsub("\n$", "")
        git(dir, { "status", "--porcelain=v1", "-z", "--untracked-files=normal", "--", "." }, function(stdout)
            if is_stale() then
                return
            end

            local statuses, untracked = parse_git_status(stdout, prefix)
            vim.api.nvim_buf_clear_namespace(buf, git_ns, 0, -1)
            for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, true)) do
                local status = untracked and "??" or statuses[(line:gsub("/$", ""))]
                if line ~= "" and line ~= ".git/" and status then
                    local text, hl = git_status_sign(status)
                    vim.api.nvim_buf_set_extmark(buf, git_ns, i - 1, 0, {
                        sign_text = text,
                        sign_hl_group = hl,
                    })
                end
            end
        end)
    end)
end

function M.init()
    local icons = require("mini.icons")
    icons.setup()
    icons.mock_nvim_web_devicons()

    local group = vim.api.nvim_create_augroup("anttikivi.dir.render", {})
    vim.api.nvim_create_autocmd("User", {
        group = group,
        pattern = "DirReadPost",
        desc = "Hide entries and add icons and Git status in directory listings",
        callback = function(ev)
            hide_dir_entries(ev.buf)
            add_dir_icons(ev.buf)
            vim.api.nvim_buf_clear_namespace(ev.buf, git_ns, 0, -1)
            update_dir_git_status(ev.buf)
        end,
    })

    vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained" }, {
        group = group,
        desc = "Update Git status in directory listings",
        callback = function()
            local buf = vim.api.nvim_get_current_buf()
            if vim.bo[buf].filetype == "directory" then
                update_dir_git_status(buf)
            end
        end,
    })
end

return M

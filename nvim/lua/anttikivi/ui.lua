local M = {}

local ns = vim.api.nvim_create_namespace("anttikivi.dir.icons")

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

function M.init()
    local icons = require("mini.icons")
    icons.setup()
    icons.mock_nvim_web_devicons()

    vim.api.nvim_create_autocmd("User", {
        group = vim.api.nvim_create_augroup("anttikivi.dir.icons", {}),
        pattern = "DirReadPost",
        desc = "Add icons to directory listing",
        callback = function(ev)
            add_dir_icons(ev.buf)
        end,
    })
end

return M

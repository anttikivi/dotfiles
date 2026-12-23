local cmp = require("blink.cmp")

--- Get the file type icon for a path completion item.
---@param ctx blink.cmp.DrawItemContext
---@return string? icon
---@return string? hl
local function path_icon(ctx)
    if ctx.source_id ~= "path" then
        return nil, nil
    end
    local category = ctx.kind == "Folder" and "directory" or "file"
    local icon, hl = require("mini.icons").get(category, ctx.label)
    return icon, hl
end

cmp.setup({
    completion = {
        documentation = {
            auto_show = true,
        },
        menu = {
            draw = {
                components = {
                    kind_icon = {
                        text = function(ctx)
                            return (path_icon(ctx) or ctx.kind_icon) .. ctx.icon_gap
                        end,
                        highlight = function(ctx)
                            local _, hl = path_icon(ctx)
                            return { { group = hl or ctx.kind_hl, priority = 20000 } }
                        end,
                    },
                },
            },
        },
    },
    keymap = {
        preset = "default",
    },
    sources = {
        default = { "lsp", "path", "snippets", "buffer" },
    },
})

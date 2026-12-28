---@type vim.lsp.Config
return {
    -- The npm package uses a different name for the command than nvim-lspconfig.
    cmd = { "actions-languageserver", "--stdio" },
}

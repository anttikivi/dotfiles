local target = vim.env.RUST_ANALYZER_TARGET

---@type vim.lsp.Config
return {
    settings = {
        ["rust-analyzer"] = {
            cargo = { target = target ~= "" and target or nil },
            check = { command = "clippy" },
        },
    },
}

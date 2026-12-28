vim.loader.enable()

require("anttikivi.options")
require("anttikivi.keymaps")
require("anttikivi.autocmds")

vim.pack.add({
    "https://github.com/anttikivi/granite.nvim",
    "https://github.com/anttikivi/substratum.vim",
    "https://github.com/folke/lazydev.nvim",
    "https://github.com/ibhagwan/fzf-lua",
    "https://github.com/lewis6991/gitsigns.nvim",
    "https://github.com/mfussenegger/nvim-lint",
    "https://github.com/neovim/nvim-lspconfig",
    {
        src = "https://github.com/nvim-mini/mini.icons",
        version = "stable",
    },
    "https://github.com/nvim-treesitter/nvim-treesitter",
    {
        src = "https://github.com/saghen/blink.cmp",
        version = "v1.10.2",
    },
    "https://github.com/stevearc/conform.nvim",
})

vim.filetype.add({
    extension = {
        h = "c",
        tf = "opentofu",
        tfvars = "opentofu-vars",
        tofu = "opentofu",
        tofuvars = "opentofu-vars",
    },
    pattern = {
        [".*/defaults/.*%.ya?ml"] = "yaml.ansible",
        [".*/group_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/host_vars/.*%.ya?ml"] = "yaml.ansible",
        [".*/molecule/.*%.ya?ml"] = "yaml.ansible",
        [".*/playbook.*%.ya?ml"] = "yaml.ansible",
        [".*/roles/.*/handlers/.*%.ya?ml"] = "yaml.ansible",
        [".*/tasks/.*%.ya?ml"] = "yaml.ansible",
        [".*/%.github/.*%.ya?ml"] = { "yaml", { priority = 10 } },
    },
})

require("anttikivi.formatter")
require("anttikivi.lsp").init()

vim.diagnostic.config({ virtual_text = true })

require("anttikivi.linter")
require("anttikivi.treesitter")
require("anttikivi.cmp")
require("anttikivi.nav")
require("anttikivi.ui").init()

require("granite").setup({
    transparent = true,
})

vim.cmd.colorscheme("granite")

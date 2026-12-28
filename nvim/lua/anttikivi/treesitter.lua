require("nvim-treesitter").install({
    "astro",
    "awk",
    "bash",
    "c",
    "cmake",
    "cpp",
    "css",
    "go",
    "gomod",
    "gosum",
    "gowork",
    "html",
    "javascript",
    "json",
    "lua",
    "make",
    "markdown",
    "meson",
    "php",
    "powershell",
    "python",
    "rust",
    "terraform",
    "tsx",
    "typescript",
    "toml",
    "vim",
    "xml",
    "yaml",
    "zig",
    "zsh",
})

vim.treesitter.language.register("terraform", { "opentofu", "opentofu-vars" })

vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("treesitter", { clear = true }),
    callback = function(ev)
        if not pcall(vim.treesitter.start, ev.buf) then
            return
        end

        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        vim.wo[0][0].foldmethod = "expr"

        if
            vim.treesitter.query.get(vim.treesitter.language.get_lang(ev.match) --[[@as string]], "indents")
        then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

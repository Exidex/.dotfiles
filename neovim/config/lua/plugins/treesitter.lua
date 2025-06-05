return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    config = function()
        local parser_install_dir = vim.fn.stdpath "data" .. "/treesitter-parsers"
        vim.opt.runtimepath:append(parser_install_dir)

        require("nvim-treesitter.configs").setup({
            parser_install_dir = parser_install_dir,
            auto_install = false, -- auto_install installes whatever is not in ensure_installed, installed in nix
            sync_install = false, -- installed in nix
            highlight = {
                enable = true,
            },
            indent = {
                enable = true
            },
        })
    end
}

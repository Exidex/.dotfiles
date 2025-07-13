return {
    {
        'neovim/nvim-lspconfig',
        dependencies = {
            "j-hui/fidget.nvim",
        },
        config = function()
            vim.lsp.enable('nixd')
            -- rust-analyzer enabled automatically
        end,
    },
    {
        'mrcjkb/rustaceanvim',
        version = '^6',
        lazy = false, -- this plugin is already lazy
    }
}

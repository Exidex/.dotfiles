return {
    {
        'neovim/nvim-lspconfig',
        dependencies = {
            "j-hui/fidget.nvim",
        },
        config = function()
            vim.lsp.enable('nixd')

            require("fidget").setup({})
        end,
    },
}

-- https://github.com/xiantang/darcula-dark.nvim
return {
    --"xiantang/darcula-dark.nvim",
    'AlexvZyl/nordic.nvim',
    dependencies = {
        "nvim-treesitter/nvim-treesitter",
    },
    priority = 1000,
    lazy = false,
    config = function()
        --vim.cmd.colorscheme("darcula-dark")
        require('nordic').load({
            telescope = {
                style = 'classic',
            },
        })
    end,
}

return {
    {
        "j-hui/fidget.nvim",
        config = function()
            require("fidget").setup({
                notification = {
                    override_vim_notify = true
                }
            })
        end,
    },
    {
        -- without this, at end of file (given that the file is bigger than full screen hight) the last line will always be the last line of the editor without some space
        'Aasim-A/scrollEOF.nvim',
        event = { 'CursorMoved', 'WinScrolled' },
        config = function()
            require("scrollEOF").setup({})
        end,
    },
    {
        "carbon-steel/detour.nvim",
        config = function()
            require("detour").setup({})
        end
    },
}

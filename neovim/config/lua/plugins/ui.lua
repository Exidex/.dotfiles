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
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = {
            preset = "helix",
            plugins = {
                marks = false,
                registers = false,
                spelling = {
                    enabled = false
                },
                presets = {
                    operators = false,
                    motions = false,
                    text_objects = false,
                    windows = false,
                    nav = false
                }
            },
            spec = {
                { "<leader>s",  mode = "n", group = "File content search" },
                { "<leader>sk", mode = "n", group = "Exact, case-sensitive" },
                { "<leader>sl", mode = "n", group = "Regex, case-sensitive" },
            }
        },
    }
}

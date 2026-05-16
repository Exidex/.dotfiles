return {
    'nvim-telescope/telescope.nvim',
    tag = '0.1.8',
    dependencies = { 'nvim-lua/plenary.nvim' },
    config = function()
        local telescope = require('telescope')
        telescope.setup({
            defaults = {
                mappings = {
                    i = {
                        ["<Tab>"] = require('telescope.actions').toggle_selection,
                        ["<S-Tab>"] = false,
                        ["<C-Down>"] = require('telescope.actions').cycle_history_next,
                        ["<C-Up>"] = require('telescope.actions').cycle_history_prev,
                    },
                    n = {
                        ["<Tab>"] = require('telescope.actions').toggle_selection,
                        ["<S-Tab>"] = false,
                        ["<C-Down>"] = require('telescope.actions').cycle_history_next,
                        ["<C-Up>"] = require('telescope.actions').cycle_history_prev,
                    }
                },
                layout_strategy = "vertical",
            }
        })
        telescope.load_extension('workspaces')
    end
}

return {
    {
        'echasnovski/mini.starter',
        dependencies = { 'natecraddock/workspaces.nvim' },
        version = false,
        config = function()
            local starter = require('mini.starter')
            -- todo setup actions to register workspace/workspace dir
            starter.setup({
                items = {
                    { action = 'Telescope workspaces', name = 'Search', section = 'Projects' },
                    starter.sections.telescope(),
                    starter.sections.builtin_actions(),
                },
            })
        end
    },
    {
        'natecraddock/sessions.nvim',
        config = function()
            require('sessions').setup({
                events = { "BufEnter", "FocusLost" }
            })
        end
    },
    {
        'natecraddock/workspaces.nvim',
        config = function()
            require('workspaces').setup({
                auto_open = true, -- calling 'neovim' (no args) from terminal automatically open workspace for current dir if there is one
                hooks = {
                    open_pre = {
                        function(name, path)
                            local old_path = require('workspaces').path();
                            if old_path then
                                local session_file = old_path .. ".exidex-nvim/session.nvim";
                                require("sessions").save(session_file)
                            end
                        end
                    },

                    open = {
                        function(name, path)
                            local session_file = path .. ".exidex-nvim/session.nvim";
                            if vim.loop.fs_stat(session_file) then
                                require("sessions").load(session_file)
                            else
                                require("sessions").save(session_file)
                                require('telescope.builtin').find_files()
                            end
                        end
                    }
                },
            })
        end
    },
    {
        'exidex/projects',
        dependencies = { 'natecraddock/workspaces.nvim' },
        config = function()
            require('projects').setup()
        end,
    }
}

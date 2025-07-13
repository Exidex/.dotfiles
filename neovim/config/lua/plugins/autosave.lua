return {
    {
        "okuuva/auto-save.nvim",
        version = '^1.0.0',
        config = function()
            require('auto-save').setup({
                notification = {
                    override_vim_notify = true
                }
            })

            local group = vim.api.nvim_create_augroup('autosave', {})

            vim.api.nvim_create_autocmd('User', {
                pattern = 'AutoSaveWritePost',
                group = group,
                callback = function(opts)
                    if opts.data.saved_buffer ~= nil then
                        require('fidget').notify('File saved', nil, {
                            ttl = 1
                        })
                    end
                end,
            })
        end,
    },
}

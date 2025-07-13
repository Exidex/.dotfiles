return {
    {
        "okuuva/auto-save.nvim",
        version = '^1.0.0',
        config = function()
            require('auto-save').setup({
                condition = function(buf)
                    local workspace_path = require('workspaces').path();
                    if not workspace_path then
                        return false
                    end

                    local file_path = vim.api.nvim_buf_get_name(buf)

                    if file_path:sub(1, #workspace_path) == workspace_path then
                        return true
                    end

                    return false
                end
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

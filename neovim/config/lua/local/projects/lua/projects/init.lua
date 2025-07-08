local M = {}

function M.setup()
    vim.api.nvim_create_autocmd("BufEnter", {
        pattern = "*",
        callback = function()
            local path = require('workspaces').path();
            if path then
                vim.opt_local.undofile = true
            end
        end
    })
end

return M

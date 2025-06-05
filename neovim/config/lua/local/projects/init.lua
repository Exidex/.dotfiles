local group = vim.api.nvim_create_augroup("project", { clear = true })
vim.api.nvim_create_autocmd("DirChanged", {
    pattern = "global",
    group = group,
    callback = function()
        vim.notify("test", vim.log.levels.ERROR)
    end,
})

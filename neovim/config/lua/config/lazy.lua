local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local lazyrepo = "https://github.com/folke/lazy.nvim.git"
    local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
    if vim.v.shell_error ~= 0 then
        vim.api.nvim_echo({
            { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
            { out,                            "WarningMsg" },
            { "\nPress any key to exit..." },
        }, true, {})
        vim.fn.getchar()
        os.exit(1)
    end
end
vim.opt.rtp:prepend(lazypath)

-- vim.g.neovide_remember_window_size = true
vim.g.neovide_position_animation_length = 0
vim.g.neovide_cursor_animation_length = 0.00
vim.g.neovide_cursor_trail_size = 0
vim.g.neovide_cursor_animate_in_insert_mode = false
vim.g.neovide_cursor_animate_command_line = false
vim.g.neovide_scroll_animation_far_lines = 0
vim.g.neovide_scroll_animation_length = 0.1

vim.opt.scrolloff = 15

vim.opt.swapfile = false
-- default shada file is used
-- undofile is enabled for in-project files only

vim.opt.showmode = false -- handled by lualine
vim.opt.fillchars = { eob = " " }
vim.opt.list = true
vim.opt.listchars = { tab = '――', space = '·', nbsp = '␣' }
vim.opt.number = true
vim.opt.wrap = false
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4

-- TODO this doesn't work (in neovide?)
--vim.api.nvim_set_keymap('n', '<PageUp>', '<C-u>', { noremap = true, silent = true })
--vim.api.nvim_set_keymap('n', '<PageDown', '<C-d>', { noremap = true, silent = true })
--vim.api.nvim_set_keymap('i', '<PageUp>', '<C-o><C-u>', { noremap = true, silent = true })
--vim.api.nvim_set_keymap('i', '<PageDown', '<C-o><C-d>', { noremap = true, silent = true })

-- Setup `mapleader` and `maplocalleader` before loading lazy.nvim so that mappings are correct.
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Global LSP mappings
-- todo what is this?
--vim.keymap.set("n", "<leader>e", vim.diagnostic.open_float)
--vim.keymap.set("n", "<leader>q", vim.diagnostic.setloclist)
vim.keymap.set("n", "[d", vim.diagnostic.goto_prev)
vim.keymap.set("n", "]d", vim.diagnostic.goto_next)

vim.keymap.set("n", "<leader>q", '<cmd>bdelete<cr>')

vim.keymap.set('n', '<leader>se', '<cmd>Telescope find_files<cr>', { desc = 'Find files' })
vim.keymap.set('n', '<leader>sb', '<cmd>Telescope buffers<cr>', { desc = 'List buffers' })
vim.keymap.set('n', '<leader>sh', '<cmd>Telescope help_tags<cr>', { desc = 'Find help' })


local function ripgrep(append)
    local result = { "rg", "--color=never", "--no-heading", "--with-filename", "--line-number", "--column" }
    for _, v in ipairs(append) do
        table.insert(result, v)
    end
    return result
end

vim.keymap.set(
    'n',
    '<leader>sf',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--ignore-case", "--fixed-strings" }),
            prompt_title = 'Project file content search - exact, case-insensitive',
        })
    end,
    { desc = 'Project file content search - exact, case-insensitive' }
)

vim.keymap.set(
    'n',
    '<leader>skf',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--case-sensitive", "--fixed-strings" }),
            prompt_title = 'Project file content search - exact, case-sensitive',
        })
    end,
    { desc = 'Project file content search - exact, case-sensitive' }
)

vim.keymap.set(
    'n',
    '<leader>slf',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--case-sensitive" }),
            prompt_title = 'Project file content search - regex, case-sensitive',
        })
    end,
    { desc = 'Project file content search - regex, case-sensitive' }
)


-- todo rg clap -g '!*.toml' -g '*.toml'

-- Open help files only in a float
vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function(event)
        local filetype = vim.bo[event.buf].filetype
        local file_path = event.match

        if file_path:match "/doc/" ~= nil then
            -- Only run if the filetype is a help file
            if filetype == "help" or filetype == "markdown" then
                -- Get the newly opened help window
                -- and attempt to open a Detour() float
                local help_win = vim.api.nvim_get_current_win()
                local ok = require("detour").Detour()

                -- If we successfully create a float of the help file
                -- Close the split
                if ok then
                    vim.api.nvim_win_close(help_win, false)
                end
            end
        end
    end,
})

vim.keymap.set('t', '<Esc>', '<C-\\><C-n>', { desc = 'Exit insert mode in terminal' })

-- terminal auto insert
vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
    callback = function()
        if vim.opt.buftype:get() == "terminal" then
            vim.cmd.startinsert()
        end
    end
})

-- More LSP mappings
vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("UserLspConfig", {}),
    callback = function(ev)
        local opts = { buffer = ev.buf, noremap = true, silent = true }
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
        vim.keymap.set('n', '<C-k>', vim.lsp.buf.signature_help, opts)
        vim.keymap.set('n', 'gf', vim.lsp.buf.declaration, opts)
        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
        vim.keymap.set('n', 'gy', vim.lsp.buf.type_definition, opts)
        vim.keymap.set('n', 'gi', vim.lsp.buf.implementation, opts)
        vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
        vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, opts)
        vim.keymap.set({ "n", "v" }, "<leader>.", vim.lsp.buf.code_action, opts)
        -- vim.lsp.buf.selection_range()
        -- vim.lsp.buf.typehierarchy()
        -- vim.lsp.buf.workspace_diagnostics()

        vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, opts)
        vim.keymap.set('n', '<leader>q', vim.diagnostic.setloclist, opts)
        vim.keymap.set('n', '[d', vim.diagnostic.goto_prev, opts)
        vim.keymap.set('n', ']d', vim.diagnostic.goto_next, opts)
    end,
})

require("lazy").setup({
    spec = {
        { import = "plugins" },
    },
    dev = {
        path = vim.fn.expand("$HOME/.config/nvim/lua/local"),
        patterns = { "exidex" }
    },
    lockfile = vim.fn.expand("$HOME/.config/home-manager/lazy-lock.json"),
})

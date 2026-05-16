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

local function strip(s)
   return s:match( "^%s*(.-)%s*$" )
end

local function vimgrep_entry_maker(opts)
    local function get_path_and_pos(str, sep)
        local result = {}
        local regex = ("([^%s]+)"):format(sep)
        for token in str:gmatch(regex) do
            table.insert(result, token)
        end
        local filepath, row, col = unpack(result, 1, 3)
        local text = table.concat(result, ":", 4, #result)
        return filepath, row, col, strip(text)
    end

    -- from https://github.com/ushmz/dotfiles/blob/6b7d74e58df6fd2976a36afcc850e9b17ab4c793/.config/nvim/lua/plugins/configs/telescope/entry_maker.lua#L53
    local function get_path_and_tail(file_path)
        local tail = require("telescope.utils").path_tail(file_path)
        local path_without_tail = require("plenary.strings").truncate(file_path, #file_path - #tail, "")
        local directory = require("telescope.utils").transform_path({ path_display = { "truncate" } }, path_without_tail)

        return tail, directory
    end

    local displayer = require("telescope.pickers.entry_display").create({
        separator = "",
        items = {
            { remaining = true }, -- Matched line text
            { width = nil },      -- Space
            { width = nil },      -- Parent directory path
            { width = nil },      -- File name
            { width = nil },      -- Separator (Colon)
            { width = nil },      -- Matched char position (line number)
            { width = nil },      -- Separator (Colon)
            { width = nil },      -- Matched char position (column)
        },
    })

    return function(line)
        local entry_maker = require("telescope.make_entry").gen_from_vimgrep(opts or {})
        local entry = entry_maker(line)

        entry.display = function(et)
            local filepath, row, col, text = get_path_and_pos(et.value, ":")
            local filename, directory_path = get_path_and_tail(filepath)

            return displayer({
                { text,                  "Comment" },
                " ",
                { directory_path .. "/", "Directory" },
                { filename,              nil },
                { ":",                   "Comment" },
                { row,                   "Number" },
                { ":",                   "Comment" },
                { col,                   "Number" },
            })
        end
        return entry
    end
end

vim.keymap.set(
    'n',
    '<leader>sf',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--ignore-case", "--fixed-strings" }),
            entry_maker = vimgrep_entry_maker(),
            prompt_title = 'Find in files - exact, case-insensitive',
        })
    end,
    { desc = 'Find in files - exact, case-insensitive' }
)

vim.keymap.set(
    'n',
    '<leader>sk',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--case-sensitive", "--fixed-strings" }),
            entry_maker = vimgrep_entry_maker(),
            prompt_title = 'Find in files - exact, case-sensitive',
        })
    end,
    { desc = 'Find in files - exact, case-sensitive' }
)

vim.keymap.set(
    'n',
    '<leader>sj',
    function()
        require('telescope.builtin').live_grep({
            vimgrep_arguments = ripgrep({ "--case-sensitive" }),
            entry_maker = vimgrep_entry_maker(),
            prompt_title = 'Find in files - regex, case-sensitive',
        })
    end,
    { desc = 'Find in files - regex, case-sensitive' }
)

vim.keymap.set(
    'n',
    '<leader>sl',
    function()
        local pickers = require("telescope.pickers")
        local finders = require("telescope.finders")
        local conf = require("telescope.config").values
        local actions = require("telescope.actions")
        local action_state = require("telescope.actions.state")
        local themes = require('telescope.themes')

        local theme = themes.get_dropdown({})

        -- https://github.com/BurntSushi/ripgrep/blob/master/GUIDE.md#manual-filtering-globs
        local results = {
            "*.rs",
            "*.java",
            "*.kt",
            "*.lua"
        }

        pickers
            .new(theme, {
                prompt_title = "File type filters",
                finder = finders.new_table {
                    results = results,
                },
                sorter = conf.generic_sorter({}),
                attach_mappings = function(prompt_bufnr, map)
                    actions.select_default:replace(function()
                        actions.close(prompt_bufnr)
                        local selection = action_state.get_selected_entry().value

                        require('telescope.builtin').live_grep({
                            vimgrep_arguments = ripgrep({ "--ignore-case", "--fixed-strings", "--glob", selection }),
                            prompt_title = 'Find in files - regex, case-sensitive, file type (' .. selection .. ')',
                        })
                    end)
                    return true
                end,
            })
            :find()
    end,
    { desc = 'Find in files - file type filter, ..' }
)

-- Open help files only in a float
vim.api.nvim_create_autocmd("BufWinEnter", {
    callback = function(event)
        local filetype = vim.bo[event.buf].filetype
        local file_path = event.match

        if file_path:match("/doc/") ~= nil then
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

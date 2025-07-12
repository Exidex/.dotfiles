local function selectioncount()
    local mode = vim.fn.mode(true)
    local line_start, col_start = vim.fn.line('v'), vim.fn.col('v')
    local line_end, col_end = vim.fn.line('.'), vim.fn.col('.')
    local chars = vim.fn.wordcount()["visual_chars"]
    local lines = math.abs(line_start - line_end) + 1
    local cols = math.abs(col_start - col_end) + 1
    if mode:match('') then
        return string.format('%d chars %d lines %d cols', chars, lines, cols)
    elseif mode:match('V') or line_start ~= line_end then
        return string.format('%d chars %d lines', chars, lines)
    elseif mode:match('v') then
        return string.format('%d chars', chars)
    else
        return ''
    end
end

return {
    {
        'nvim-lualine/lualine.nvim',
        config = function()
            require('lualine').setup({
                options = {
                    icons_enabled = false,
                    component_separators = '',
                    section_separators = '',
                },
                sections = {
                    lualine_a = { 'mode' },
                    lualine_b = { 'branch', 'diff', 'diagnostics' },
                    lualine_c = {
                        require('plugins.lualine_components.filepath')
                    },
                    lualine_x = {
                        'location',
                        selectioncount,
                    },
                    lualine_y = {
                        'filetype',
                        {
                            'lsp_status',
                            symbols = {
                                spinner = {}, -- displayed by fidget
                                done = '',
                                separator = ' ',
                            },
                        },
                    },
                    lualine_z = {
                        {
                            'encoding',
                            show_bomb = true -- show BOM marker
                        },
                        {
                            'fileformat',
                            icons_enabled = true, -- doesn't actuall add icons, just uses symbols below
                            symbols = {
                                unix = 'LF',
                                dos = 'CRLF',
                                mac = 'CR',
                            }
                        },
                    },
                }
            })
        end
    }
}

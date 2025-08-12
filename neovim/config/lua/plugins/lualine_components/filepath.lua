local lualine_require = require('lualine_require')
local modules = lualine_require.lazy_require({
    utils = 'lualine.utils.utils',
    utils_notices = 'lualine.utils.notices',
    highlight = 'lualine.highlight',
})
local M = lualine_require.require('lualine.component'):extend()

local git_status_output = ""

function M:init(options)
    M.super.init(self, options)
    self.hl_added = self:create_hl('Added', 'added')
    self.hl_modified = self:create_hl('Changed', 'modified') -- todo change color to the accurate one
    self.hl_unstaged = self:create_hl('Character', 'unstaged')
    self.hl_ignored = self:create_hl('CopilotSuggestion', 'ignored')
    self.hl_tests = self:create_hl('TSNamespace', 'tests') -- todo use
    self.hl_outside_project = self:create_hl('CopilotSuggestion', 'outside-project')
    self.hl_non_project = self:create_hl('TSFunctionCall', 'non-project')
    self.hl_readonly = self:create_hl('TSFunctionCall', 'readonly') -- todo change color, todo use

    modules.utils.define_autocmd('BufEnter', "lua require('plugins.lualine_components.filepath').update_git_status()")
    modules.utils.define_autocmd('BufWritePost', "lua require('plugins.lualine_components.filepath').update_git_status()")
    M.update_git_status();
end

function M.update_git_status()
    git_status_output = vim.fn.system("git status --porcelain --ignored " .. vim.fn.expand('%:p'))
end

function M:update_status(is_focused)
    local workspace_path = require('workspaces').path();
    local path = vim.fn.expand('%:p') -- absolute path to current file
    local home = vim.fn.expand("~")

    if path == '' then
        return '[-]'
    end

    if not workspace_path then
        return vim.fn.expand('%:p:~')
    end

    local first_status_half = git_status_output:sub(1, 1)
    local second_status_half = git_status_output:sub(2, 2)
    if first_status_half == "" then
        first_status_half = " "
    end
    if second_status_half == "" then
        second_status_half = " "
    end

    local file_hl
    if first_status_half == "!" and second_status_half == "!" then
        file_hl = self:format_hl(self.hl_ignored)
    elseif first_status_half == "?" and second_status_half == "?" then
        file_hl = self:format_hl(self.hl_unstaged)
    elseif first_status_half == "A" or second_status_half == "A" then
        file_hl = self:format_hl(self.hl_added)
    elseif first_status_half == " " and second_status_half == " " then
        file_hl = self:get_default_hl()
    else
        file_hl = self:format_hl(self.hl_modified)
    end

    local filename = path:match("^.+/(.+)$")
    local no_filename_path = path:sub(1, #path - #filename)
    local file_segment = file_hl .. filename .. self:get_default_hl()

    local workspace_relative_path = nil
    if no_filename_path:sub(1, #workspace_path) == workspace_path then
        workspace_relative_path = no_filename_path:sub(#workspace_path)
    end

    if workspace_relative_path then
        local home_relative_workspace_path = nil
        if workspace_path:sub(1, #home) == home then
            home_relative_workspace_path = workspace_path:sub(#home + 1)
        end

        if home_relative_workspace_path then
            home_relative_workspace_path = home_relative_workspace_path:sub(1, #home_relative_workspace_path - 1) -- remove / at the end
            return self:format_hl(self.hl_outside_project) .. "~" .. home_relative_workspace_path .. self:get_default_hl() .. workspace_relative_path .. file_segment
        else
            workspace_path = workspace_path:sub(1, #workspace_path - 1) -- remove / at the end
            return self:format_hl(self.hl_outside_project) .. workspace_path .. self:get_default_hl() .. workspace_relative_path .. file_segment
        end
    else
        local home_relative_no_filename_path = nil
        if no_filename_path:sub(1, #home) == home then
            home_relative_no_filename_path = no_filename_path:sub(#home + 1)
        end

        if home_relative_no_filename_path then
            return self:format_hl(self.hl_non_project) .. "~" .. home_relative_no_filename_path .. filename .. self:get_default_hl()
        else
            -- this is also used when buffer is not a file
            return self:format_hl(self.hl_non_project) .. path .. self:get_default_hl()
        end
    end
end

return M

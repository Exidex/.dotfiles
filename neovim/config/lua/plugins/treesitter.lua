local parser_install_dir = vim.fn.stdpath "data" .. "/treesitter-parsers"
vim.opt.runtimepath:append(parser_install_dir)

return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    main = 'nvim-treesitter.configs', -- Sets main module to use for opts
    opts = {
      parser_install_dir = parser_install_dir,
      --ensure_installed = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' },
      ensure_installed = { 'nix' },
      auto_install = false, -- auto_install installes that ever is not in ensure_installed
      sync_install = true,
      highlight = {
        enable = true,
      },
    },
}

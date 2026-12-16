local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    '--single-branch',
    'https://github.com/folke/lazy.nvim.git',
    lazypath,
  })
  assert(vim.v.shell_error == 0, output)
end

vim.opt.runtimepath:prepend(lazypath)

require('lazy').setup({
  spec = { { import = 'plugins' } },
  dev = { path = '~/Documents/code/nvim' },
  install = { colorscheme = { 'default' } },
  ui = { border = require('custom').border },
  diff = { cmd = 'diffview.nvim' },
  performance = {
    rtp = {
      disabled_plugins = { 'gzip', 'matchit', 'netrwPlugin', 'spellfile', 'tarPlugin', 'tutor' },
    },
  },
})

vim.keymap.set('n', '<leader>ol', '<Cmd>Lazy<CR>', { silent = true, desc = 'Plugin manager' })

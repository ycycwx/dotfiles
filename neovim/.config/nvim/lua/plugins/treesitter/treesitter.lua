---@type LazyPluginSpec
return {
  'nvim-treesitter/nvim-treesitter',
  branch = 'main',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    local ts = require('nvim-treesitter')
    local parsers = {
      'cpp',
      'css',
      'go',
      'html',
      'javascript',
      'json',
      'lua',
      'markdown',
      'markdown_inline',
      'python',
      'rust',
      'svelte',
      'tsx',
      'typescript',
      'vim',
      'vimdoc',
      'vue',
      'yaml',
      'zig',
    }
    -- Avoid loading the installer and full parser registry on normal starts.
    local installed = ts.get_installed('parsers')
    for _, lang in ipairs(parsers) do
      if not vim.list_contains(installed, lang) then
        ts.install(parsers)
        break
      end
    end
  end,
}

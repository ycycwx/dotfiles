local custom = require('custom')

local function picker(key, name, desc)
  return {
    '<leader>' .. key,
    function()
      require('fzf-lua')[name]()
    end,
    desc = desc,
  }
end

return {
  'ibhagwan/fzf-lua',
  init = function()
    vim.ui.select = function(...)
      require('fzf-lua').register_ui_select({ winopts = { height = 0.4 } })
      vim.ui.select(...)
    end
  end,
  cmd = { 'FzfLua' },
  opts = {
    hls = {
      normal = 'NormalFloat',
      border = 'FloatBorder',
      title = 'FloatTitle',
      preview_normal = 'NormalFloat',
      preview_border = 'FloatBorder',
      preview_title = 'FloatTitle',
    },
    fzf_colors = {
      ['fg'] = { 'fg', 'NormalFloat' },
      ['bg'] = { 'bg', 'NormalFloat' },
      ['hl'] = { 'fg', 'Statement' },
      ['fg+'] = { 'fg', 'NormalFloat' },
      ['bg+'] = { 'bg', 'CursorLine' },
      ['hl+'] = { 'fg', 'Statement' },
      ['info'] = { 'fg', 'PreProc' },
      ['prompt'] = { 'fg', 'Conditional' },
      ['pointer'] = { 'fg', 'Exception' },
      ['marker'] = { 'fg', 'Keyword' },
      ['spinner'] = { 'fg', 'Label' },
      ['header'] = { 'fg', 'Comment' },
      ['gutter'] = { 'bg', 'NormalFloat' },
    },
    files = {
      formatter = 'path.filename_first',
    },
    winopts = {
      border = custom.border,
    },
    lsp = {
      symbols = {
        symbol_icons = custom.icons.kind,
      },
    },
  },
  keys = {
    picker('ff', 'files', 'Files'),
    picker('fb', 'buffers', 'Buffers'),
    picker('f?', 'help_tags', 'Help tags'),
    picker('fh', 'oldfiles', 'Old files'),
    picker('fm', 'marks', 'Marks'),
    picker('fs', 'lsp_document_symbols', 'Document Symbols'),
    picker('fS', 'lsp_workspace_symbols', 'Workspace Symbols'),
    picker('fc', 'colorschemes', 'Colorscheme'),
    picker('fH', 'highlights', 'Highlights'),
    picker('fJ', 'jumps', 'Jumplist'),
    picker('fw', 'live_grep_native', 'Live grep'),
    picker('fr', 'registers', 'Registers'),
    picker('fk', 'keymaps', 'Keymaps'),
    picker('fgc', 'git_commits', 'Commits'),
    picker('fgb', 'git_branches', 'Branches'),
    picker('fgt', 'git_tags', 'Tags'),
    picker('fde', 'dap_commands', 'Commands'),
    picker('fdc', 'dap_configurations', 'Configurations'),
    picker('fdb', 'dap_breakpoints', 'Breakpoints'),
    picker('fdv', 'dap_variables', 'Variables'),
    picker('fdf', 'dap_frames', 'Frames'),
  },
}

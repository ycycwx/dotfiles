return {
  'akinsho/bufferline.nvim',
  event = 'VeryLazy',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  init = function()
    vim.o.showtabline = 2
    vim.o.tabline = ' '
  end,
  opts = {
    options = {
      mode = 'tabs',
      show_close_icon = false,
      buffer_close_icon = '🗙',
    },
  },
  keys = function()
    local keys = {
      { '<M-S-Right>', '<Cmd>+tabmove<CR>', desc = 'Move tab to next' },
      { '<M-S-Left>', '<Cmd>-tabmove<CR>', desc = 'Move tab to previous' },
      { '<leader>bc', '<Cmd>BufferLinePickClose<CR>', desc = 'Close' },
      { '<leader>bse', '<Cmd>BufferLineSortByExtension<CR>', desc = 'By extension' },
      { '<leader>bsd', '<Cmd>BufferLineSortByDirectory<CR>', desc = 'By directory' },
      { '<leader>bst', '<Cmd>BufferLineSortByTabs<CR>', desc = 'By tabs' },
    }
    for i = 1, 9 do
      table.insert(keys, {
        '<leader>' .. i,
        '<Cmd>BufferLineGoToBuffer ' .. i .. '<CR>',
        desc = 'Go to tab ' .. i,
      })
    end
    return keys
  end,
}

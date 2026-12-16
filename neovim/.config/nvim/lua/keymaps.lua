local map = vim.keymap.set
local silent = { silent = true }

-- Keep the native clear-search, diff refresh and multicursor reset before remapping Ctrl-L.
map('n', '<leader>c', vim.fn.maparg('<C-l>', 'n'), { silent = true, desc = 'Clear search and cursors' })
map('i', 'jk', '<Esc>')
map('', { '<Up>', '<Down>', '<Left>', '<Right>' }, '<Nop>')

map({ 'n', 'v' }, '<C-j>', '5j', silent)
map({ 'n', 'v' }, '<C-k>', '5k', silent)
map('n', '<C-h>', '<C-w>h', silent)
map('n', '<C-l>', '<C-w>l', silent)
map('n', '<C-n>', '*', silent)
map('v', '<', '<gv', silent)
map('v', '>', '>gv', silent)
map('n', '<C-t>', '<Cmd>Term<CR>', silent)

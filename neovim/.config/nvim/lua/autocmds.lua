local group = vim.api.nvim_create_augroup('ycycwx', {})

local function breakindent(bo)
  if vim.tbl_contains({ 'text', 'markdown', 'org' }, bo.filetype) then
    return ''
  end
  return 'shift:' .. (bo.expandtab and bo.shiftwidth > 0 and bo.shiftwidth or bo.tabstop)
end

-- WinNew copies the active window's options before WinEnter, even across tabs.
local active_win = vim.api.nvim_get_current_win()
vim.api.nvim_create_autocmd('WinEnter', {
  group = group,
  callback = function(ev)
    active_win = ev.win
  end,
})

local function update_breakindent(ev)
  local buf = ev.buf == 0 and vim.api.nvim_get_current_buf() or ev.buf
  local bo, b = vim.bo[buf], vim.b[buf]
  if bo.buftype ~= '' then
    return
  end

  -- Nvim restores window-local options separately for each buffer in each window.
  local auto = b.auto_indents or {}
  for id in pairs(auto) do
    if not vim.api.nvim_win_is_valid(tonumber(id)) then
      auto[id] = nil
    end
  end
  if ev.event == 'WinNew' then
    auto[tostring(ev.win)] = auto[tostring(active_win)]
  end

  local indent = breakindent(bo)
  for _, win in ipairs(vim.fn.win_findbuf(buf)) do
    local wo, id = vim.wo[win][0], tostring(win)
    local current = wo.breakindentopt
    if current == auto[id] or (auto[id] == nil and (current == '' or current == indent)) then
      if current ~= indent then
        wo.breakindentopt = indent
      end
      auto[id] = indent
    else
      -- Remember explicit overrides, including an empty value.
      auto[id] = false
    end
  end
  b.auto_indents = auto
end

vim.api.nvim_create_autocmd({ 'FileType', 'BufEnter', 'WinNew' }, { group = group, callback = update_breakindent })
vim.api.nvim_create_autocmd('OptionSet', {
  group = group,
  pattern = { 'expandtab', 'shiftwidth', 'tabstop' },
  callback = update_breakindent,
})

local function is_binary()
  return vim.bo.binary or vim.fn.search([[\%x00]], 'cnw') ~= 0
end

vim.api.nvim_create_autocmd('BufRead', {
  group = group,
  callback = function(ev)
    local bo, b = vim.bo[ev.buf], vim.b[ev.buf]
    if bo.buftype ~= '' then
      return
    end
    -- Reloading a file can leave EditorConfig's text cleanup hooks on the buffer.
    if is_binary() then
      if vim.fn.exists('#nvim.editorconfig') == 1 then
        vim.api.nvim_clear_autocmds({ group = 'nvim.editorconfig', event = 'BufWritePre', buffer = ev.buf })
      end
      b.before_binary = b.before_binary or { editorconfig = b.editorconfig, fixendofline = bo.fixendofline }
      b.editorconfig, bo.fixendofline = false, false
    elseif b.before_binary then
      b.editorconfig, bo.fixendofline = b.before_binary.editorconfig, b.before_binary.fixendofline
      b.before_binary = nil
    end
    local line, col = unpack(vim.api.nvim_buf_get_mark(ev.buf, '"'))
    if vim.api.nvim_win_get_buf(ev.win) == ev.buf and line >= 1 and line <= vim.api.nvim_buf_line_count(ev.buf) then
      vim.api.nvim_win_set_cursor(ev.win, { line, col })
    end
  end,
})

vim.api.nvim_create_autocmd({
  'FocusGained',
  'BufEnter',
  'CursorHold',
}, {
  group = group,
  desc = 'Reload buffer on focus',
  callback = function()
    if vim.fn.getcmdwintype() == '' then
      vim.cmd('checktime')
    end
  end,
})

vim.api.nvim_create_autocmd('BufLeave', { group = group, pattern = 'term://*', command = 'stopinsert' })

vim.api.nvim_create_autocmd('TextYankPost', {
  --- A specific group easy to override
  group = vim.api.nvim_create_augroup('highlight_on_yank', {}),
  desc = 'Briefly highlight yanked text',
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd('BufEnter', {
  group = group,
  command = 'setlocal formatoptions-=c formatoptions-=r formatoptions-=o',
})

-- Filetype specific
vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = 'qf',
  desc = 'Disallow change buf for quickfix',
  callback = function()
    vim.wo.winfixbuf = true
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  group = group,
  pattern = { 'go', 'xml', 'html', 'xhtml', 'css', 'scss', 'lua', 'yaml' },
  callback = function(ev)
    -- On external reload, EditorConfig can run before FileType.
    local bo, ec = vim.bo[ev.buf], vim.b[ev.buf].editorconfig or {}
    local width = ev.match == 'go' and 4 or 2
    if not ec.indent_size then
      bo.shiftwidth = width
    end
    if not ec.tab_width and not ec.indent_size then
      bo.tabstop = width
    end
    if ev.match == 'go' and not ec.indent_style then
      bo.expandtab = false
    end
  end,
})

local function colorcolumn(bo, ec)
  if vim.tbl_contains({ 'text', 'markdown', 'html', 'xhtml', 'javascript' }, bo.filetype) then
    return ''
  end
  if type(ec) == 'table' and ec.max_line_length then
    return bo.textwidth > 0 and '+1' or ''
  end
  return vim.go.colorcolumn
end

local function start_treesitter(buf)
  local bo, b = vim.bo[buf], vim.b[buf]
  local stats = vim.uv.fs_stat(vim.api.nvim_buf_get_name(buf))
  local large = stats and stats.size > 100 * 1024
  if not large and pcall(vim.treesitter.start, buf) then
    bo.indentexpr = require('nvim-treesitter').indentexpr
    b.treesitter_folds = true
  elseif large or b.treesitter_folds then
    -- The Lua ftplugin may have started highlighting before our first FileType event.
    vim.treesitter.stop(buf)
    b.treesitter_folds = nil
    if bo.indentexpr == require('nvim-treesitter').indentexpr then
      bo.indentexpr = ''
    end
  end
end

local function set_folds(wo, fold, initial)
  local expr = wo.foldexpr
  -- The Lua ftplugin restores the string form on reload.
  local native = expr == '0' or expr == 'v:lua.vim.treesitter.foldexpr()'
  local managed = expr == vim.treesitter.foldexpr or expr == vim.lsp.foldexpr
  if wo.diff or not (native or managed) then
    return
  end
  if fold and wo.foldmethod == 'manual' and native and (initial or expr == '0') then
    wo.foldexpr, wo.foldmethod = fold, 'expr'
  elseif wo.foldmethod == 'expr' and not fold then
    wo.foldmethod, wo.foldexpr = vim.go.foldmethod, vim.go.foldexpr
  elseif wo.foldmethod == 'expr' and expr ~= fold then
    wo.foldexpr = fold
  end
end

-- Let Nvim remember local overrides. Only keep the previous defaults for this buffer.
local function update_windows(buf, initial)
  local wins = vim.fn.win_findbuf(buf)
  if #wins == 0 then
    return
  end
  local bo, b = vim.bo[buf], vim.b[buf]
  local column = colorcolumn(bo, b.editorconfig)
  local fold = b.treesitter_folds and vim.treesitter.foldexpr
  local filter = { bufnr = buf, method = 'textDocument/foldingRange' }
  if fold and bo.filetype == 'lua' and #vim.lsp.get_clients(filter) > 0 then
    fold = vim.lsp.foldexpr
  end
  for _, win in ipairs(wins) do
    local wo = vim.wo[win][0]
    if bo.buftype == '' and (wo.colorcolumn == vim.go.colorcolumn or wo.colorcolumn == b.auto_column) then
      wo.colorcolumn = column
    end
    set_folds(wo, fold, initial)
  end
  b.auto_column = column
end

-- BufEnter runs after EditorConfig and before modelines.
local function refresh(ev)
  local buf = ev.buf == 0 and vim.api.nvim_get_current_buf() or ev.buf
  local diff = ev.event == 'OptionSet' and ev.match == 'diff'
  if ev.event == 'FileType' then
    local initial = not vim.b[buf].treesitter_folds
    start_treesitter(buf)
    update_windows(buf, initial)
  elseif ev.event == 'LspDetach' or diff then
    -- Wait for Nvim to remove the client or restore pre-diff window options.
    vim.schedule(function()
      update_windows(buf, diff)
    end)
  else
    update_windows(buf)
  end
end

vim.api.nvim_create_autocmd({ 'FileType', 'BufEnter', 'LspAttach', 'LspDetach' }, { group = group, callback = refresh })
vim.api.nvim_create_autocmd('OptionSet', {
  group = group,
  pattern = 'diff',
  callback = refresh,
})

vim.api.nvim_create_autocmd('TermOpen', {
  group = group,
  command = 'setlocal listchars= nonumber norelativenumber nocursorline | startinsert',
})

vim.api.nvim_create_autocmd('BufWritePre', {
  group = group,
  desc = 'Trim trailing whitespace unless EditorConfig controls it or Markdown needs it',
  callback = function(ev)
    local bo, ec = vim.bo[ev.buf], vim.b[ev.buf].editorconfig
    if bo.buftype ~= '' or not bo.modifiable or bo.filetype == 'markdown' then
      return
    end
    if (type(ec) == 'table' and ec.trim_trailing_whitespace ~= nil) or is_binary() then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[silent keepjumps keeppatterns %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('eslint_format_on_save', {}),
  callback = function()
    if vim.fn.exists(':LspEslintFixAll') ~= 0 then
      vim.cmd('LspEslintFixAll')
    end
  end,
})

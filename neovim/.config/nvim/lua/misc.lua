local custom = require('custom')

vim.cmd([[command! Term botright vsplit term://$SHELL]])

vim.cmd.packadd('nvim.undotree')

-- Remove help information from the popup menu.
vim.cmd.aunmenu([[PopUp.How-to\ disable\ mouse]])
vim.cmd.aunmenu([[PopUp.-1-]])

local function project_root(file)
  local roots = {}
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
    if client.root_dir then
      roots[vim.fn.resolve(client.root_dir)] = true
    end
    for _, folder in ipairs(client.workspace_folders or {}) do
      if vim.startswith(folder.uri, 'file:') then
        roots[vim.fn.resolve(vim.uri.to_fname(folder.uri))] = true
      end
    end
  end

  for dir in vim.fs.parents(file) do
    if roots[dir] then
      return dir
    end
  end
  return vim.fs.root(vim.fs.dirname(file), {
    '.git',
    'pnpm-workspace.yaml',
    { 'package.json', 'Cargo.toml', 'go.mod', 'pyproject.toml', 'Makefile' },
  })
end

vim.api.nvim_create_user_command('Rooter', function()
  local file = vim.api.nvim_buf_get_name(0)
  local root = vim.bo.buftype == '' and file ~= '' and project_root(vim.fn.resolve(file))
  if not root then
    vim.notify('No project root found for this buffer')
    return
  end
  vim.cmd.tcd({ args = { root }, magic = { file = false } })
  vim.cmd.pwd()
end, { desc = 'Set tab directory to project root' })

vim.diagnostic.config({
  virtual_text = {
    spacing = 4,
    prefix = '●',
    severity = vim.diagnostic.severity.ERROR,
  },
  float = {
    severity_sort = true,
    source = 'if_many',
  },
  severity_sort = true,
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = custom.icons.diagnostic.error,
      [vim.diagnostic.severity.WARN] = custom.icons.diagnostic.warn,
      [vim.diagnostic.severity.HINT] = custom.icons.diagnostic.hint,
      [vim.diagnostic.severity.INFO] = custom.icons.diagnostic.info,
    },
  },
})

vim.api.nvim_create_autocmd('LspAttach', {
  desc = 'LSP buffer keymaps',
  callback = function(args)
    local function map(lhs, rhs, desc)
      vim.keymap.set('n', lhs, rhs, { buf = args.buf, desc = desc })
    end
    map('gd', vim.lsp.buf.definition, 'Definition')
    map('gD', vim.lsp.buf.declaration, 'Declaration')
    map('gI', vim.lsp.buf.implementation, 'Implementation')
    map('ge', vim.diagnostic.open_float, 'Open diagnostic float')
  end,
})

vim.lsp.codelens.enable()
vim.lsp.inlay_hint.enable()

do
  local ok, ui2 = pcall(require, 'vim._core.ui2')
  if ok and ui2 and ui2.enable then
    pcall(ui2.enable, {})
  end
end

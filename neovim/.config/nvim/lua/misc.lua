local custom = require('custom')

-- Enable the build-in undotree plugin.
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
        roots[vim.fn.resolve(vim.uri_to_fname(folder.uri))] = true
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
    local bufnr = args.buf

    -- 0.12 only provides `gri`/`grt` by default, so keep the old `gd`/`gD`/`gI` muscle memory.
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, {
      buffer = bufnr,
      desc = 'Definition',
    })
    vim.keymap.set('n', 'gD', vim.lsp.buf.declaration, {
      buffer = bufnr,
      desc = 'Declaration',
    })
    vim.keymap.set('n', 'gI', vim.lsp.buf.implementation, {
      buffer = bufnr,
      desc = 'Implementation',
    })
    -- 0.12 default diagnostic float is `<C-W>d`; keep `ge` as a shorter alias.
    vim.keymap.set('n', 'ge', vim.diagnostic.open_float, {
      buffer = bufnr,
      desc = 'Open diagnostic float',
    })
  end,
})

vim.lsp.codelens.enable()
vim.lsp.inlay_hint.enable()
-- Disabled while using `github/copilot.vim` to avoid duplicate ghost text and
-- conflicting accept mappings with the builtin Copilot inline completion flow.
-- vim.lsp.inline_completion.enable()
vim.lsp.enable({
  'cssls',
  'eslint',
  'emmylua_ls',
  'gh_actions_ls',
  'jsonls',
  'oxfmt',
  'oxlint',
  'pyright',
  'rust_analyzer',
  'svelte',
  'tailwindcss',
  'vtsls',
  'vue_ls',
})

do
  local ok, ui2 = pcall(require, 'vim._core.ui2')
  if ok and ui2 and ui2.enable then
    pcall(ui2.enable, {})
  end
end

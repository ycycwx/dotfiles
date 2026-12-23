---@type LazyPluginSpec
return {
  'WhoIsSethDaniel/mason-tool-installer.nvim',
  dependencies = { 'mason.nvim' },
  opts = function()
    local tools = {
      -- Language servers (Mason package names).
      'css-lsp',
      'emmylua_ls',
      'eslint-lsp',
      'json-lsp',
      'rust-analyzer',
      'svelte-language-server',
      'tailwindcss-language-server',
      'vtsls',
      'vue-language-server',

      -- Format these dotfiles. Leave Prettier and Oxc to each project.
      'stylua',
    }

    return {
      ensure_installed = tools,
      -- Skip the registry refresh when all tools are already installed.
      run_on_start = not vim.iter(tools):all(require('mason-registry').is_installed),
    }
  end,
}

---@type LazyPluginSpec
return {
  'neovim/nvim-lspconfig',
  dependencies = { 'mason.nvim' },
  config = function()
    -- Let nvim-lspconfig find the project before checking its local tools.
    local function installed_locally(cmd, root)
      return root and vim.fn.executable(vim.fs.joinpath(root, 'node_modules/.bin', cmd)) == 1
    end

    local function installed(cmd, root)
      return vim.fn.executable(cmd) == 1 or installed_locally(cmd, root)
    end

    local server_commands = {
      oxfmt = { 'oxfmt' },
      oxlint = { 'oxlint', 'vp' },
      tailwindcss = { 'tailwindcss-language-server' },
    }
    for name, commands in pairs(server_commands) do
      local find_root = vim.lsp.config[name].root_dir
      vim.lsp.config(name, {
        root_dir = function(bufnr, on_dir)
          find_root(bufnr, function(root)
            for _, cmd in ipairs(commands) do
              if installed(cmd, root) then
                return on_dir(root)
              end
            end
          end)
        end,
      })
    end

    -- Resolve the project before checking for a local YAML server.
    vim.lsp.config('yamlls', {
      root_dir = function(bufnr, on_dir)
        local cmd = 'yaml-language-server'
        local root = vim.fs.root(bufnr, function(name, dir)
          return name == '.git' or (name == 'node_modules' and installed_locally(cmd, dir))
        end)
        if installed(cmd, root) then
          on_dir(root)
        end
      end,
    })

    vim.lsp.enable({
      'cssls',
      'eslint',
      'emmylua_ls',
      'jsonls',
      'oxfmt',
      'oxlint',
      'rust_analyzer',
      'svelte',
      'tailwindcss',
      'vtsls',
      'vue_ls',
      'yamlls',
    })

    -- Mason has added its bin directory to PATH by now.
    for _, name in ipairs({ 'gh_actions_ls', 'pyright' }) do
      if vim.fn.executable(vim.lsp.config[name].cmd[1]) == 1 then
        vim.lsp.enable(name)
      end
    end

    vim.api.nvim_create_user_command('LspInfo', 'checkhealth vim.lsp', { desc = 'LSP health' })
    vim.api.nvim_create_user_command('LspLog', function()
      vim.cmd.edit(vim.lsp.log.get_filename())
    end, { desc = 'Open the Nvim LSP client log' })
  end,
}

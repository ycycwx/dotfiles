local function project_formatter(bufnr)
  local conform = require('conform')
  local oxfmt = conform.get_formatter_info('oxfmt', bufnr)
  local prettier = conform.get_formatter_info('prettier', bufnr)

  -- The nearest config wins, with oxfmt preferred on a tie.
  local formatter
  if oxfmt.cwd and (not prettier.cwd or #oxfmt.cwd >= #prettier.cwd) then
    formatter = oxfmt
  elseif prettier.cwd then
    formatter = prettier
  end

  -- Oxfmt bundles the Svelte plugin, but needs the project's compiler.
  if formatter and vim.bo[bufnr].filetype == 'svelte' then
    local dependency = formatter.name == 'oxfmt' and 'svelte' or 'prettier-plugin-svelte'
    if not vim.fs.root(bufnr, 'node_modules/' .. dependency) then
      return
    end
  end
  return formatter
end

local function web_formatters(bufnr)
  local formatter = project_formatter(bufnr)
  if vim.bo[bufnr].filetype == 'svelte' then
    -- A project CLI may silently skip Svelte. Prefer the Svelte LSP for manual formatting.
    return { formatter and formatter.name, lsp_format = 'prefer', name = 'svelte' }
  end
  return { formatter and formatter.name or 'prettier', lsp_format = 'never' }
end

return {
  'stevearc/conform.nvim',
  event = 'BufWritePre',
  cmd = 'ConformInfo',
  opts = {
    default_format_opts = { lsp_format = 'fallback' },
    format_on_save = function(bufnr)
      local by_ft = require('conform').formatters_by_ft
      if by_ft[vim.bo[bufnr].filetype] ~= web_formatters then
        return
      end
      local formatter = project_formatter(bufnr)
      if not formatter then
        return
      end
      if not formatter.available then
        vim.notify_once(formatter.available_msg or (formatter.name .. ' unavailable'), vim.log.levels.WARN)
        return
      end
      return { formatters = { formatter.name }, timeout_ms = 1000, lsp_format = 'never' }
    end,
    formatters = {
      prettier = {
        -- The Svelte plugin may be installed but not enabled in this project.
        prepend_args = function(_, ctx)
          return vim.bo[ctx.buf].filetype == 'svelte' and { '--ignore-unknown' } or {}
        end,
      },
      oxfmt = {
        -- A Vite config alone does not mean the project uses oxfmt.
        cwd = function(_, ctx)
          return vim.fs.root(ctx.dirname, {
            { '.oxfmtrc.json', '.oxfmtrc.jsonc', 'oxfmt.config.ts', 'oxfmt.config.mts' },
          })
        end,
      },
    },
    formatters_by_ft = {
      lua = { 'stylua' },
      nix = { 'nixfmt' },
      python = { 'isort', 'black' },
      go = { 'gofumpt', 'goimports' },

      html = web_formatters,
      css = web_formatters,
      less = web_formatters,
      scss = web_formatters,
      javascript = web_formatters,
      typescript = web_formatters,
      javascriptreact = web_formatters,
      typescriptreact = web_formatters,
      vue = web_formatters,
      svelte = web_formatters,
      json = web_formatters,
      jsonc = web_formatters,
      yaml = web_formatters,
      markdown = web_formatters,
      graphql = web_formatters,
    },
  },
  keys = {
    {
      '<leader>fj',
      function()
        require('conform').format({ async = true })
      end,
      desc = 'Format Document',
      mode = { 'n', 'v' },
    },
  },
}

return {
  'ravitemer/mcphub.nvim',
  cmd = 'MCPHub',
  dependencies = { 'nvim-lua/plenary.nvim' },
  build = 'npm install -g mcp-hub@latest',
  config = function()
    local config = vim.fn.expand('~/.mcpservers.json')
    if vim.fn.filereadable(config) == 0 then
      return
    end
    require('mcphub').setup({
      config = config,
      port = 3113,
      shutdown_delay = 0,
      log = { level = vim.log.levels.WARN, to_file = false, prefix = 'MCPHub' },
    })
  end,
}

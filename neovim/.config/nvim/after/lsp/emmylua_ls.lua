---@type vim.lsp.Config
return {
  before_init = function(_, config)
    -- EmmyLua prefers `emmylua` over `Lua`; use lazydev's settings namespace.
    config.settings.emmylua = nil
  end,
  on_attach = function(client)
    client.server_capabilities.documentFormattingProvider = false
  end,
  settings = {
    Lua = {
      completion = {
        postfix = '.',
      },
      hint = {
        enable = true,
      },
      codeLens = {
        enable = true,
      },
      semanticTokens = {
        renderDocumentationMarkup = false,
      },
    },
  },
}

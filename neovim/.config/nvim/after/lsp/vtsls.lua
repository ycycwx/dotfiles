-- Mason installs the Vue TypeScript plugin alongside the Vue language server.
local vue = vim.fs.joinpath(vim.fn.stdpath('data'), 'mason/packages/vue-language-server/node_modules/@vue')
if not vim.uv.fs_stat(vue .. '/typescript-plugin') then
  return {}
end

---@type vim.lsp.Config
return {
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue' },
  settings = {
    vtsls = {
      tsserver = {
        globalPlugins = {
          {
            name = '@vue/typescript-plugin',
            location = vue .. '/language-server',
            languages = { 'vue' },
            configNamespace = 'typescript',
          },
        },
      },
    },
  },
}

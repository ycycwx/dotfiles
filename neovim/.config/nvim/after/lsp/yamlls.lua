---@type vim.lsp.Config
return {
  settings = {
    yaml = {
      keyOrdering = false,
      schemaStore = { enable = false, url = '' },
    },
  },
  before_init = function(_, config)
    config.settings.yaml.schemas = require('schemastore').yaml.schemas({
      -- Avoid matching unrelated deploy.yaml files.
      ignore = { 'Deployer Recipe' },
    })
  end,
}

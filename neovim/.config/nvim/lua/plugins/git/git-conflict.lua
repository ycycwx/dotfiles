return {
  'akinsho/git-conflict.nvim',
  -- Derive conflict colors from the active theme's DiffText and DiffAdd.
  event = 'ColorScheme',
  opts = {
    default_mappings = {
      ours = 'co',
      theirs = 'ct',
      none = 'c0',
      both = 'cb',
      next = ']x',
      prev = '[x',
    },
  },
}

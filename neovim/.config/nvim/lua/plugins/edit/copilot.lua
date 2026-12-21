return {
  'github/copilot.vim',
  lazy = false,
  init = function()
    -- Use the bundled language server to avoid an npx download at startup.
    vim.g.copilot_version = false
  end,
  config = function()
    vim.g.copilot_filetypes = {
      registers = 0,
      markdown = 1,
    }

    vim.keymap.set(
      'i',
      '<C-J>',
      'copilot#Accept("<CR>")',
      { silent = true, script = true, expr = true, replace_keycodes = false }
    )

    vim.keymap.set('i', '<M-NL>', '<Cmd>Copilot<CR>')
  end,
}

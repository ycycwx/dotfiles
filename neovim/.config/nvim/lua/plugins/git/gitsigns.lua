local custom = require('custom')

return {
  'lewis6991/gitsigns.nvim',
  event = 'VeryLazy',
  dependencies = 'nvim-lua/plenary.nvim',
  keys = {
    {
      '<leader>gB',
      function()
        require('gitsigns').blame()
      end,
      desc = 'Blame',
    },
  },
  opts = {
    word_diff = true,
    attach_to_untracked = true,
    preview_config = {
      border = custom.border,
    },
    on_attach = function(bufnr)
      local gitsigns = require('gitsigns')
      local function move(opts)
        if vim.wo.diff then
          vim.cmd.normal({ opts.forward and ']c' or '[c', bang = true })
        else
          gitsigns.nav_hunk(opts.forward and 'next' or 'prev')
        end
      end
      local function jump(forward)
        return function()
          local repeatable = require('nvim-treesitter-textobjects.repeatable_move')
          repeatable.make_repeatable_move(move)({ forward = forward })
        end
      end
      vim.keymap.set('n', ']h', jump(true), { buf = bufnr, desc = 'Next hunk' })
      vim.keymap.set('n', '[h', jump(false), { buf = bufnr, desc = 'Previous hunk' })

      -- Actions
      vim.keymap.set('n', '<leader>gs', gitsigns.stage_hunk, { buf = bufnr, desc = 'Stage hunk' })
      vim.keymap.set('v', '<leader>gs', function()
        gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, { buf = bufnr, desc = 'Stage hunk' })
      vim.keymap.set('n', '<leader>gr', gitsigns.reset_hunk, { buf = bufnr, desc = 'Reset hunk' })
      vim.keymap.set('v', '<leader>gr', function()
        gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') })
      end, { buf = bufnr, desc = 'Reset hunk' })
      vim.keymap.set('n', '<leader>gu', gitsigns.undo_stage_hunk, { buf = bufnr, desc = 'Undo stage hunk' })
      vim.keymap.set('n', '<leader>gS', gitsigns.stage_buffer, { buf = bufnr, desc = 'Stage buffer' })
      vim.keymap.set('n', '<leader>gR', gitsigns.reset_buffer, { buf = bufnr, desc = 'Reset buffer' })
      vim.keymap.set('n', '<leader>gp', gitsigns.preview_hunk, { buf = bufnr, desc = 'Preview hunk' })
      vim.keymap.set('n', '<leader>gb', function()
        gitsigns.blame_line({
          full = true,
          ignore_whitespace = true,
        })
      end, { buf = bufnr, desc = 'Blame line' })

      vim.keymap.set('n', '<leader>tD', gitsigns.toggle_deleted, { buf = bufnr, desc = 'Toggle deleted lines' })
      vim.keymap.set('n', '<leader>tb', gitsigns.toggle_current_line_blame, { buf = bufnr, desc = 'Line blame' })

      -- Leave Visual mode first so Gitsigns can start a fresh linewise selection.
      vim.keymap.set({ 'o', 'x' }, { 'ih', 'ah' }, ':<C-U>Gitsigns select_hunk<CR>', {
        buf = bufnr,
        silent = true,
        desc = 'Git hunk',
      })
    end,
  },
  config = function(_, opts)
    require('gitsigns').setup(opts)

    local function set_hl()
      vim.api.nvim_set_hl(0, 'GitSignsChangeLn', { link = 'DiffText' })
      vim.api.nvim_set_hl(0, 'GitSignsDeleteLn', { link = 'DiffDelete' })

      vim.api.nvim_set_hl(0, 'GitSignsAddInline', { link = 'GitSignsAddLn' })
      vim.api.nvim_set_hl(0, 'GitSignsDeleteInline', { link = 'GitSignsDeleteLn' })
      vim.api.nvim_set_hl(0, 'GitSignsChangeInline', { link = 'GitSignsChangeLn' })
    end
    set_hl()
    vim.api.nvim_create_autocmd('ColorScheme', {
      desc = 'Set gitsigns highlights',
      callback = set_hl,
    })
  end,
}

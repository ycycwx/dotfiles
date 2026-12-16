return {
  'numToStr/Comment.nvim',
  init = function()
    vim.keymap.del('n', 'gcc')
  end,
  keys = {
    { 'gc', mode = { 'n', 'v' }, desc = 'Comment toggle linewise' },
    { 'gb', mode = { 'n', 'v' }, desc = 'Comment toggle blockwise' },
  },
  opts = function()
    local commentstring = require('ts_context_commentstring.integrations.comment_nvim').create_pre_hook()
    return {
      pre_hook = function(ctx)
        -- Script/style injections may not have been parsed before the first redraw.
        if vim.bo.filetype == 'svelte' or vim.bo.filetype == 'vue' then
          local parser = vim.treesitter.get_parser()
          if parser then
            parser:parse({ ctx.range.srow - 1, ctx.range.srow })
          end
        end
        return commentstring(ctx)
      end,
    }
  end,
}

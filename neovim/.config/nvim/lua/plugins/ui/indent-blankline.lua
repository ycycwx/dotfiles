local function has_start_marker(level)
  -- Tree-sitter returns -1 for new lines until it recomputes the folds.
  return type(level) == 'string' and level:sub(1, 1) == '>'
end

local function starts_fold(lnum)
  -- Native expressions mark adjacent folds at the same level with ">".
  if vim.wo.foldmethod == 'expr' then
    local expr = vim.wo.foldexpr
    if expr == vim.treesitter.foldexpr or expr == 'v:lua.vim.treesitter.foldexpr()' then
      return has_start_marker(vim.treesitter.foldexpr(lnum))
    elseif expr == vim.lsp.foldexpr or expr == 'v:lua.vim.lsp.foldexpr()' then
      return has_start_marker(vim.lsp.foldexpr(lnum))
    end
  end

  local level = vim.fn.foldlevel(lnum)
  return level > 0 and (lnum == 1 or level > vim.fn.foldlevel(lnum - 1) or vim.fn.foldclosed(lnum) == lnum)
end

return {
  'lukas-reineke/indent-blankline.nvim',
  event = 'VeryLazy',
  opts = { indent = { char = '▏', tab_char = '▏' } },
  config = function(_, opts)
    require('ibl').setup(opts)
    local hooks = require('ibl.hooks')

    -- Leave room for the fold icon without changing the indentation of the body.
    hooks.register(hooks.type.VIRTUAL_TEXT, function(_, bufnr, row, text)
      if not text[1] or text[1][1] ~= opts.indent.char or bufnr ~= vim.api.nvim_get_current_buf() then
        return text
      end
      if starts_fold(row + 1) then
        text[1] = { ' ', { '@ibl.whitespace.char.1' } }
      end
      return text
    end)
  end,
}

return {
  'nvim-treesitter/nvim-treesitter-textobjects',
  branch = 'main',
  opts = {
    select = { lookahead = true, include_surrounding_whitespace = true },
    move = { set_jumps = true },
  },
  keys = function()
    local modes = { 'n', 'x', 'o' }
    -- Leave comma free for which-key and the double-leader Neo-tree mapping.
    local keys = {
      {
        ';',
        function()
          require('nvim-treesitter-textobjects.repeatable_move').repeat_last_move()
        end,
        mode = modes,
        desc = 'Repeat last move',
      },
    }

    for key, desc in pairs({
      f = 'Move to next char',
      F = 'Move to previous char',
      t = 'Move before next char',
      T = 'Move before previous char',
    }) do
      table.insert(keys, {
        key,
        function()
          return require('nvim-treesitter-textobjects.repeatable_move')['builtin_' .. key .. '_expr']()
        end,
        expr = true,
        mode = modes,
        desc = desc,
      })
    end

    for key, node in pairs({ a = 'parameter', f = 'function', c = 'class', j = 'conditional', l = 'loop', n = 'number' }) do
      local label = node == 'parameter' and 'argument' or node
      local number = node == 'number'
      local capture = '@' .. node .. (number and '.inner' or '.outer')

      if not number then
        for prefix, part in pairs({ a = 'outer', i = 'inner' }) do
          table.insert(keys, {
            prefix .. key,
            function()
              require('nvim-treesitter-textobjects.select').select_textobject('@' .. node .. '.' .. part)
            end,
            mode = { 'x', 'o' },
            desc = part .. ' ' .. label,
          })
        end
      end

      -- Visual [n, ]n, [N and ]N belong to Nvim's native node selection.
      local function move(lhs, method, desc)
        table.insert(keys, {
          lhs,
          function()
            require('nvim-treesitter-textobjects.move')[method](capture)
          end,
          mode = number and { 'n', 'o' } or modes,
          desc = desc,
        })
      end
      move(']' .. key, 'goto_next_start', 'Next ' .. label .. ' start')
      move(']' .. key:upper(), 'goto_next_end', 'Next ' .. label .. ' end')
      move('[' .. key, 'goto_previous_start', 'Previous ' .. label .. ' start')
      move('[' .. key:upper(), 'goto_previous_end', 'Previous ' .. label .. ' end')
    end
    return keys
  end,
}

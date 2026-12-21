return {
  {
    'nvim-mini/mini.ai',
    dependencies = { 'nvim-mini/mini.extra' },
    config = function()
      local ai = require('mini.ai')
      ai.setup {
        n_lines = 500,
        mappings = {
          around_last = '',
          inside_last = '',
          around_next = '',
          inside_next = '',
        },
        custom_textobjects = {
          o = ai.gen_spec.treesitter { -- code block
            a = { '@block.outer', '@conditional.outer', '@loop.outer' },
            i = { '@block.inner', '@conditional.inner', '@loop.inner' },
          },
          f = ai.gen_spec.treesitter { a = '@function.outer', i = '@function.inner' }, -- function
          c = ai.gen_spec.treesitter { a = '@class.outer', i = '@class.inner' }, -- class
          d = { '%f[%d]%d+' }, -- digits
          -- g = MiniExtra.gen_ai_spec.buffer(), -- whole buffer, use 'v_al' in nvim-0.13 instead
          i = require('mini.extra').gen_ai_spec.indent(),
        },
      }
    end,
  },
  {
    'nvim-mini/mini.extra',
    opts = {},
  },
}

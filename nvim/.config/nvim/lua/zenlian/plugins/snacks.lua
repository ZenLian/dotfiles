return {
  'folke/snacks.nvim',
  opts = {
    notifier = {
      enabled = true,
      style = 'minimal',
      top_down = false,
    },
    bigfile = { enabled = true },
    -- quickfile = { enabled = true },
    indent = { enabled = true },
    words = {
      enabled = true,
    },
    zen = {
      toggles = {
        dim = false,
        git_signs = false,
        mini_diff_signs = false,
        diagnostics = false,
        inlay_hints = false,
      },
    },
    toggle = {
      color = {
        enabled = 'green',
        disabled = 'white',
      },
      wk_desc = {
        enabled = '',
        disabled = '',
      },
    },
    styles = {
      zen = {
        backdrop = { transparent = false, blend = 75 },
      },
    },
  },
  config = function(_, opts)
    vim.g.snacks_animate = false
    require('snacks').setup(opts)

    Snacks.toggle.option('wrap', { name = 'Word Wrap' }):map('<leader>\\w')
    Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map('<leader>\\L')
    Snacks.toggle.line_number():map('<leader>\\l')
    Snacks.toggle.indent():map('<leader>\\i')
    Snacks.toggle.dim():map('<leader>\\d')
    Snacks.toggle.zen():map('<leader>\\z')
    Snacks.toggle.words():map('<leader>\\W')
    Snacks.toggle.diagnostics():map('<leader>\\x')

    vim.keymap.set('n', '[[', function()
      Snacks.words.jump(-1, true)
    end, { desc = 'Previous Word' })
    vim.keymap.set('n', ']]', function()
      Snacks.words.jump(1, true)
    end, { desc = 'Next Word' })

    vim.keymap.set('n', '<leader>nn', function()
      Snacks.notifier.show_history()
    end, { desc = 'Notifier History' })
  end,
}

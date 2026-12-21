return {
  'folke/which-key.nvim',
  opts = {
    preset = 'helix',
    spec = {
      { '<leader><tab>', group = 'Tabs' },
      { '<leader>b', group = 'Buffers' },
      { '<leader>c', group = 'CodeCompanion', icon = { icon = '󱚦', color = 'red' } },
      { '<leader>f', group = 'Find(Files)' },
      { '<leader>g', group = 'Git', icon = { icon = '󰘬', color = 'orange' } },
      { '<leader>gh', group = 'Hunk' },
      { '<leader>h', group = 'Harpoon', icon = '󱕓' },
      { '<leader>ha', icon = '' },
      { '<leader>l', group = 'Language', icon = '󰅩' },
      { '<leader>n', group = 'Notifications' },
      { '<leader>p', group = 'Plugins' },
      { '<leader>s', group = 'Search' },
      { '<leader>u', group = 'UI' },
      { '<leader>x', group = 'Diagnostics' },
      { '<leader>\\', group = 'Toggles' },
      { 'gr', group = 'Lsp', icon = '󰅩' },
    },
    icons = {
      breadcrumb = '>',
      separator = '󰁔',
      rules = {
        { plugin = 'harpoon', icon = '󰒤', color = 'azure' },
      },
    },
  },
  config = function(_, opts)
    require('which-key').setup(opts)
    vim.keymap.set('n', '<leader>?', function()
      require('which-key').show {
        global = false,
      }
    end, {
      desc = 'Local keymaps (which-key)',
    })
    vim.keymap.set('n', '<c-w><space>', function()
      require('which-key').show {
        keys = '<c-w>',
        loop = true,
      }
    end, {
      desc = 'Window Hydra Mode (which-key)',
    })
  end,
}

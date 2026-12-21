return {
  'NeogitOrg/neogit',
  cmd = 'Neogit',
  keys = {
    { '<leader>gg', '<cmd>Neogit<cr>', desc = 'Neogit' },
  },
  dependencies = { 'nvim-lua/plenary.nvim' },
  opts = {
    disable_commit_confirmation = true,
    signs = {
      section = { '', '' },
      item = { '', '' },
      hunk = { '', '' },
    },
  },
}

return {
  'folke/lazydev.nvim',
  ft = 'lua',
  opts = {
    library = {
      -- Only load luvit types when the `vim.uv` word is found
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      { path = 'snacks.nvim', words = { 'Snacks' } },
      { path = 'mini.ai', words = { 'MiniAi' } },
      { path = 'mini.extra', words = { 'MiniExtra' } },
    },
  },
}

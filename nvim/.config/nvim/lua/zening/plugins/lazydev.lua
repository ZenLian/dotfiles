return {
  'folke/lazydev.nvim',
  opts = {
    library = {
      { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      { path = 'snacks.nvim', words = { 'Snacks' } },
      { path = 'mini.ai', words = { 'MiniAi' } },
      { path = 'mini.extra', words = { 'MiniExtra' } },
    },
  },
}

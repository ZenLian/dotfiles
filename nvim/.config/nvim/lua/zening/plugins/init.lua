local specs = {
  require('zening.plugins.colorscheme'),
  -- base libs
  {
    'nvim-lua/plenary.nvim',
    priority = 100,
  },
  {
    'MunifTanjim/nui.nvim',
    priority = 100,
  },
  require('zening.plugins.arborist'),
  require('zening.plugins.blink'),
  require('zening.plugins.codediff'),
  require('zening.plugins.conform'),
  require('zening.plugins.flash'),
  require('zening.plugins.fzf'),
  require('zening.plugins.gitsigns'),
  require('zening.plugins.grug-far'),
  require('zening.plugins.harpoon'),
  require('zening.plugins.heirline'),
  require('zening.plugins.lazydev'),
  require('zening.plugins.markdown'),
  require('zening.plugins.mason'),
  require('zening.plugins.mini-ai'),
  require('zening.plugins.mini-icons'),
  require('zening.plugins.mini-surround'),
  require('zening.plugins.neogen'),
  require('zening.plugins.neogit'),
  require('zening.plugins.neo-tree'),
  require('zening.plugins.oil'),
  require('zening.plugins.pairs'),
  require('zening.plugins.snacks'),
  require('zening.plugins.trouble'),
  require('zening.plugins.which-key'),
  require('zening.plugins.yazi'),
}

require('zening.pack').setup(specs)

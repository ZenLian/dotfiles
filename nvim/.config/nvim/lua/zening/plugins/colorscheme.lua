return {
  'catppuccin/nvim',
  name = 'catppuccin',
  opts = {
    flavour = 'mocha',
    term_colors = true,
    integrations = {
      blink_cmp = true,
    },
  },
  config = function(_, opts)
    local C = require('catppuccin.palettes').get_palette(opts.flavour)
    opts.custom_highlights = {
      -- Pmenu = { fg = C.text, bg = C.surface0 },
      -- PmenuSel = { fg = C.surface0, bg = C.blue },
      -- BlinkCmpLabelMatch = { fg = C.blue, style = { 'bold' } },
      --

      -- flash.nvim
      FlashLabel = { fg = C.base, bg = C.green },
    }
    require('catppuccin').setup(opts)
    vim.cmd.colorscheme('catppuccin')
  end,
  priority = 1000,
}

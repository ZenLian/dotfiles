local config = {
  strategy = {
    -- Disabled for very large files
    [''] = function(bufnr)
      local lines = vim.api.nvim_buf_line_count(bufnr)
      if lines > 10000 then
        return nil
      else
        return 'rainbow-delimiters.strategy.global'
      end
    end,
  },
  query = {
    [''] = 'rainbow-delimiters',
  },
  highlight = {
    'RainbowDelimiterRed',
    'RainbowDelimiterYellow',
    'RainbowDelimiterBlue',
    'RainbowDelimiterOrange',
    -- 'RainbowDelimiterGreen',
    'RainbowDelimiterViolet',
    'RainbowDelimiterCyan',
  },
}

return {
  'hiphish/rainbow-delimiters.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  init = function()
    vim.g.rainbow_delimiters = config
  end,
}

local function map_toggle(buf)
  Snacks.toggle({
    name = 'Render Markdown',
    get = require('render-markdown').get,
    set = require('render-markdown').set,
  }):map('<leader>\\m', { buf = buf })
end

return {
  'MeanderingProgrammer/render-markdown.nvim',
  ft = { 'markdown', 'codecompanion' },
  dependencies = { 'folke/snacks.nvim' },
  opts = {
    file_types = { 'markdown', 'codecompanion' },
    preset = 'obsidian',
    heading = {
      sign = false,
      icons = {},
    },
    code = {
      sign = false,
      width = 'block',
    },
    completions = {
      lsp = { enabled = true },
    },
  },
  config = function(_, opts)
    require('render-markdown').setup(opts)
    vim.api.nvim_create_autocmd('FileType', {
      pattern = { 'markdown' },
      callback = function(ev)
        map_toggle(ev.buf)
      end,
    })
    if vim.bo.filetype == 'markdown' then
      map_toggle(vim.api.nvim_get_current_buf())
    end
  end,
}

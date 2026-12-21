return {
  'stevearc/conform.nvim',
  opts = {
    default_format_opts = {
      timeout_ms = 1000,
      async = false,
      quiet = false,
      lsp_format = 'fallback',
    },
    formatters_by_ft = {
      lua = { 'stylua' },
      python = { 'ruff_fix', 'ruff_format', 'ruff_organize_imports' },
    },
    format_on_save = function(bufnr)
      if require('zenlian.util.format').enabled(bufnr) then
        return {}
      else
        return nil
      end
    end,
  },
  init = function()
    require('zenlian.util.format').setup()
  end,
  config = function(_, opts)
    require('conform').setup(opts)
    vim.keymap.set({ 'n', 'x' }, '<leader>lf', function()
      require('conform').format()
    end, { desc = 'Format buffer/Selection' })
  end,
}

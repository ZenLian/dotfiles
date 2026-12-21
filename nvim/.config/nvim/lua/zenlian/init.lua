-- Enable the experimental Lua module loader
vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'

-- disable some builtin plugins
local disabled_plugins = {
  'gzip',
  'matchit',
  -- 'matchparen',
  'netrw',
  'netrwPlugin',
  'tar',
  'tarPlugin',
  'tohtml',
  'tutor',
  'zip',
  'zipPlugin',
  -- disable nvim 0.13 dir/zip plugin
  'nvim_dir_plugin',
  'nvim_zip_plugin',
}
for _, name in ipairs(disabled_plugins) do
  vim.g['loaded_' .. name] = 1
end

require('zenlian.config')
-- require('zenlian.plugins')

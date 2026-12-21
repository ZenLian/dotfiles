vim.pack.add({
  { src = 'https://github.com/igmrrf/pack.nvim', branch = 'main' },
}, {
  confirm = false,
})
vim.cmd.packadd('pack.nvim')

require('pack').setup {
  use_git = false, -- Clone/update via backgrounded `git` so the UI never blocks
  plugins = {
    { 'igmrrf/pack.nvim' }, -- So pack.nvim can manage itself (updates, status, lockfile)
    { import = 'zenlian/plugins' }, -- Import specs from lua/plugins/* (files can call vim.pack.add or return a spec table)
  },
}

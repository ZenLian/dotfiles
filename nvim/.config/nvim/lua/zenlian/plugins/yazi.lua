return {
  'mikavilpas/yazi.nvim',
  cmd = 'Yazi',
  keys = {
    { '<c-e>', '<cmd>Yazi<cr>', desc = 'Explorer yazi(cfile)' },
    { '<leader>-', '<cmd>Yazi cwd<cr>', desc = 'Explorer yazi(CWD)' },
    { '<leader>/', '<cmd>Yazi toggle<cr>', desc = 'Explorer yazi(resume)' },
  },
  opts = {
    open_for_directories = true,
  },
}

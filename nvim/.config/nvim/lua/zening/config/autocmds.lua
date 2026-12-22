local function augroup(name)
  return vim.api.nvim_create_augroup('zening_' .. name, { clear = true })
end

-- Highlight on yank
vim.api.nvim_create_autocmd({ 'TextYankPost', 'TextPutPost' }, {
  desc = 'Highlight on yank or put',
  group = augroup('zn-highlight-yank'),
  callback = function()
    vim.hl.hl_op { timeout = 250 }
  end,
})

-- jump to last position when opening a buffer (see |last-position-jump|)
vim.api.nvim_create_autocmd('BufReadPost', {
  group = augroup('zn-last-loc'),
  callback = function(event)
    local buf = event.buf
    if vim.b[buf].zn_last_loc then
      return
    end
    vim.b[buf].zn_last_loc = true
    local ft = vim.bo[buf].filetype
    if ft == '' then
      ft = vim.filetype.match { buf = buf } or ''
    end
    local exclude_ft = { 'gitcommit', 'hgcommit', 'xxd', 'gitrebase' }
    if vim.tbl_contains(exclude_ft, ft) or vim.wo.diff then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- close some filetypes with <q>
vim.api.nvim_create_autocmd('FileType', {
  group = augroup('zn-close-with-q'),
  pattern = {
    'nvim-pack',
    'PlenaryTestPopup',
    'checkhealth',
    'dbout',
    'gitsigns-blame',
    'grug-far',
    'help',
    'lspinfo',
    'neotest-output',
    'neotest-output-panel',
    'neotest-summary',
    'notify',
    'qf',
    'spectre_panel',
    'startuptime',
    'tsplayground',
  },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.schedule(function()
      vim.keymap.set('n', 'q', function()
        vim.cmd('close')
        pcall(vim.api.nvim_buf_delete, event.buf, { force = true })
      end, {
        buffer = event.buf,
        silent = true,
        desc = 'Quit buffer',
      })
    end)
  end,
})

-- wrap and check for spell in text filetypes
vim.api.nvim_create_autocmd('FileType', {
  group = augroup('zn-wrap-spell'),
  pattern = { 'text', 'plaintex', 'typst', 'gitcommit', 'markdown' },
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.spell = true
  end,
})

-- Fix conceallevel for json files
vim.api.nvim_create_autocmd({ 'FileType' }, {
  group = augroup('zn-json-conceal'),
  pattern = { 'json', 'jsonc', 'json5' },
  callback = function()
    vim.opt_local.conceallevel = 0
  end,
})

-- Auto create dir when saving a file, in case some intermediate directory does not exist
vim.api.nvim_create_autocmd({ 'BufWritePre' }, {
  group = augroup('zn-auto-create-dir'),
  callback = function(event)
    if event.match:match('^%w%w+:[\\/][\\/]') then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
  end,
})

return {
  'saghen/blink.cmp',
  dependencies = {
    'saghen/blink.lib',
    'rafamadriz/friendly-snippets',
    -- sources
    'moyiz/blink-emoji.nvim',
    'MahanRahmati/blink-nerdfont.nvim',
  },
  build = function(ctx)
    -- build 时依赖可能还没安装/进 rtp，这里手动补齐后再触发编译
    local blink_lib = vim.fs.joinpath(vim.fs.dirname(ctx.path), 'blink.lib')
    if vim.fn.isdirectory(blink_lib) == 0 then
      return
    end
    local rtp = ',' .. vim.o.runtimepath .. ','
    for _, dir in ipairs({ blink_lib, ctx.path }) do
      if not rtp:find(',' .. dir .. ',', 1, true) then
        vim.opt.runtimepath:append(dir)
      end
      for _, pat in ipairs({ '/lua/?.lua', '/lua/?/init.lua' }) do
        local entry = dir .. pat
        if not package.path:find(entry, 1, true) then
          package.path = package.path .. ';' .. entry
        end
      end
    end
    require('blink.cmp').build():pwait()
  end,
  opts = {
    cmdline = {
      enabled = true,
      keymap = {
        ['<Tab>'] = { 'show', 'accept' },
      },
      completion = { menu = { auto_show = true } },
    },
    completion = {
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200,
      },
      ghost_text = {
        enabled = true,
      },
    },
    fuzzy = { implementation = 'prefer_rust_with_warning' },
    keymap = { preset = 'super-tab' },
    signature = {
      enabled = true,
    },
    sources = {
      default = {
        'lsp',
        'path',
        'snippets',
        'buffer',
        -- custom sources
        'emoji',
        'nerdfont',
      },
      providers = {
        emoji = {
          module = 'blink-emoji',
          name = 'Emoji',
          score_offset = 15, -- Tune by preference
          opts = {
            insert = true, -- Insert emoji (default) or complete its name
            ---@type string|table|fun():table
            trigger = ':',
          },
          -- should_show_items = function()
          --   return vim.tbl_contains(
          --     -- Enable emoji completion only for git commits and markdown.
          --     -- By default, enabled for all file-types.
          --     { 'gitcommit', 'markdown' },
          --     vim.o.filetype
          --   )
          -- end,
        },
        nerdfont = {
          module = 'blink-nerdfont',
          name = 'Nerd Fonts',
          score_offset = 15, -- Tune by preference
          opts = {
            insert = true, -- Insert nerdfont icon (default) or complete its name
            trigger = ':', -- Customize the trigger. Defaults to ":"
          },
        },
      },
    },
    snippets = { preset = 'default' },
  },
  config = function(_, opts)
    -- https://github.com/saghen/blink.cmp/discussions/2502
    -- shims for sources that only support v1
    package.loaded['blink.cmp.lib.async'] = (function()
      local task = require('blink.lib.task')
      task.empty = task.resolve
      task.on_completion = task.on_resolve
      task.on_failure = task.on_reject
      task.task = task
      return task
    end)()
    require('blink.cmp').setup(opts)
  end,
}

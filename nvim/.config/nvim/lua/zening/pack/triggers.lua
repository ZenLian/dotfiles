local util = require('zening.pack.util')

local M = {}

local KEYMAP_OPTS = {
  desc = true,
  expr = true,
  nowait = true,
  silent = true,
  script = true,
  unique = true,
  replace_keycodes = true,
}

local function load_by_name(name)
  return require('zening.pack.loader').load(name)
end

local function normalize_key_entries(raw)
  local entries = {}
  local list = type(raw) == 'table' and raw or { raw }
  for _, k in ipairs(list) do
    if type(k) == 'string' then
      entries[#entries + 1] = { lhs = k, rhs = nil, modes = { 'n' }, opts = {} }
    elseif type(k) == 'table' then
      local modes = k.mode or 'n'
      if type(modes) == 'string' then
        modes = { modes }
      end
      local opts = {}
      for key, value in pairs(k) do
        if KEYMAP_OPTS[key] then
          opts[key] = value
        end
      end
      entries[#entries + 1] = {
        lhs = k[1] or k.lhs,
        rhs = k[2],
        modes = modes,
        opts = opts,
      }
    end
  end
  return entries
end

local function replay_keys(lhs)
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(lhs, true, true, true), 'm', false)
end

function M.bind_real_keys(rec)
  if not rec.keys then
    return
  end
  local entries = rec._key_entries or normalize_key_entries(rec.keys)
  rec._key_entries = entries
  for _, entry in ipairs(entries) do
    if entry.lhs and entry.rhs ~= nil then
      for _, mode in ipairs(entry.modes) do
        local ok, err = pcall(vim.keymap.set, mode, entry.lhs, entry.rhs, entry.opts)
        if not ok then
          util.notify(('failed to bind key %s for %s: %s'):format(entry.lhs, rec.name, tostring(err)))
        end
      end
    end
  end
end

local function setup_key_triggers(rec)
  local entries = normalize_key_entries(rec.keys)
  rec._key_entries = entries
  for _, entry in ipairs(entries) do
    local lhs = entry.lhs
    if lhs then
      local function trigger()
        if not load_by_name(rec.name) then
          return
        end
        if entry.rhs == nil then
          replay_keys(lhs)
        elseif type(entry.rhs) == 'function' then
          local ok, err = pcall(entry.rhs)
          if not ok then
            util.notify(('key trigger %s for %s failed: %s'):format(lhs, rec.name, tostring(err)))
          end
        else
          replay_keys(lhs)
        end
      end
      for _, mode in ipairs(entry.modes) do
        local popts = vim.tbl_extend('force', {
          desc = entry.opts.desc or ('lazy load ' .. rec.name),
          nowait = true,
          silent = true,
        }, entry.opts)
        popts.expr = nil
        popts.replace_keycodes = nil
        local ok, err = pcall(vim.keymap.set, mode, lhs, trigger, popts)
        if not ok then
          util.notify(('failed to bind lazy key %s for %s: %s'):format(lhs, rec.name, tostring(err)))
        end
      end
    end
  end
end

local function augroup_name(name)
  return 'zn_pack_trigger_' .. name:gsub('[^%w_]', '_')
end

function M.remove_triggers(rec)
  if rec._augroup_created then
    pcall(vim.api.nvim_del_augroup_by_name, augroup_name(rec.name))
    rec._augroup_created = nil
  end
  if rec._cmds then
    for _, cmd in ipairs(rec._cmds) do
      pcall(vim.api.nvim_del_user_command, cmd)
    end
    rec._cmds = nil
  end
  if rec._key_entries then
    for _, entry in ipairs(rec._key_entries) do
      if entry.lhs then
        for _, mode in ipairs(entry.modes) do
          pcall(vim.keymap.del, mode, entry.lhs)
        end
      end
    end
  end
end

function M.setup_triggers(rec)
  local name = rec.name

  if rec.event or rec.ft then
    local group = vim.api.nvim_create_augroup(augroup_name(name), { clear = true })
    rec._augroup_created = true

    if rec.event then
      local events = type(rec.event) == 'table' and rec.event or { rec.event }
      for _, event in ipairs(events) do
        local ev_name, pat = event, rec.pattern
        if type(event) == 'table' then
          ev_name = event.event or event[1]
          pat = event.pattern or event[2] or rec.pattern
        elseif type(event) == 'string' then
          local e, p = event:match('^(%S+)%s+(.+)$')
          if e then
            ev_name, pat = e, p
          end
        end
        vim.api.nvim_create_autocmd(ev_name, {
          group = group,
          pattern = pat,
          once = true,
          callback = function()
            load_by_name(name)
          end,
        })
      end
    end

    if rec.ft then
      local fts = type(rec.ft) == 'table' and rec.ft or { rec.ft }
      vim.api.nvim_create_autocmd('FileType', {
        group = group,
        pattern = fts,
        once = true,
        callback = function()
          load_by_name(name)
        end,
      })
    end
  end

  if rec.cmd then
    local cmds = type(rec.cmd) == 'table' and rec.cmd or { rec.cmd }
    rec._cmds = {}
    for _, cmd in ipairs(cmds) do
      rec._cmds[#rec._cmds + 1] = cmd
      vim.api.nvim_create_user_command(cmd, function(args)
        pcall(vim.api.nvim_del_user_command, cmd)
        if not load_by_name(name) then
          return
        end
        local cmd_opts = {
          cmd = cmd,
          args = args.fargs,
          bang = args.bang,
          mods = args.smods,
        }
        if args.range == 2 then
          cmd_opts.range = { args.line1, args.line2 }
        elseif args.range == 1 then
          cmd_opts.range = { args.line1 }
        end
        if args.count and args.count ~= -1 then
          cmd_opts.count = args.count
        end
        if args.reg and args.reg ~= '' then
          cmd_opts.reg = args.reg
        end
        if not pcall(vim.cmd, cmd_opts) then
          local s = cmd
          if args.args and args.args ~= '' then
            s = s .. ' ' .. args.args
          end
          if args.bang then
            s = s .. '!'
          end
          pcall(vim.cmd, s)
        end
      end, { nargs = '*', range = true, bang = true, complete = 'file', force = true })
    end
  end

  if rec.keys then
    setup_key_triggers(rec)
  end
end

return M

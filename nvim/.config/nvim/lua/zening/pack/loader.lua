local state = require('zening.pack.state')
local triggers = require('zening.pack.triggers')
local util = require('zening.pack.util')

local M = {}

local function source_after_plugin(dir)
  if not dir or vim.fn.isdirectory(dir .. '/after/plugin') == 0 then
    return
  end
  local files = vim.fn.glob(dir .. '/after/plugin/**/*.{vim,lua}', false, true)
  table.sort(files)
  for _, file in ipairs(files) do
    pcall(vim.cmd.source, vim.fn.fnameescape(file))
  end
end

local function load_plugin(name, opts)
  opts = opts or {}
  local registry = state.registry
  local rec = registry[name]
  if not rec then
    return false
  end
  if rec.status == 'loaded' then
    return true
  end
  if rec.status == 'loading' or rec.status == 'error' then
    return false
  end
  if rec.cond ~= nil and not opts.cond_checked then
    local cond = rec.cond
    if type(cond) == 'function' then
      local ok, res = pcall(cond, { path = rec.dir, spec = rec })
      cond = ok and res
    end
    if not cond then
      return false
    end
  end
  if not rec.dir or vim.fn.isdirectory(rec.dir) == 0 then
    util.notify(('cannot load %s: directory not found (%s)'):format(name, tostring(rec.dir)))
    rec.status = 'error'
    return false
  end

  rec.status = 'loading'

  for _, dep_name in ipairs(rec.dependencies or {}) do
    local dep = registry[dep_name]
    if dep and dep.status ~= 'loaded' and dep.status ~= 'loading' then
      load_plugin(dep_name)
    end
  end

  triggers.remove_triggers(rec)

  local ok, err
  if vim.v.vim_did_init == 0 then
    -- During init.lua: only add to 'runtimepath'; Neovim startup will source
    -- plugin/ scripts once (avoids double-sourcing).
    ok, err = pcall(vim.cmd.packadd, { rec.name, bang = true })
  else
    -- After startup: full :packadd sources plugin/ scripts; source after/plugin
    -- manually as :packadd does not.
    ok, err = pcall(vim.cmd.packadd, rec.name)
    if ok then
      source_after_plugin(rec.dir)
    end
  end

  if not ok then
    rec.status = 'error'
    util.notify(('failed to packadd %s: %s'):format(name, tostring(err)))
    return false
  end

  local ctx = { path = rec.dir, spec = rec }
  local cfg_ok, cfg_err = true, nil
  if type(rec.config) == 'function' then
    cfg_ok, cfg_err = pcall(rec.config, ctx, rec.opts)
  elseif rec.config == true then
    local main = rec.main or util.resolve_main(rec.name, rec.dir)
    cfg_ok, cfg_err = pcall(function()
      require(main).setup()
    end)
  elseif rec.opts ~= nil then
    local main = rec.main or util.resolve_main(rec.name, rec.dir)
    cfg_ok, cfg_err = pcall(function()
      require(main).setup(rec.opts)
    end)
  end
  if not cfg_ok then
    util.notify(('config failed for %s: %s'):format(name, tostring(cfg_err)))
  end

  if rec.keys then
    triggers.bind_real_keys(rec)
  end

  rec.status = 'loaded'
  return true
end

M.load = load_plugin

return M

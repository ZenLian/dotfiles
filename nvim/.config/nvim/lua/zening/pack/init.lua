-- Minimal spec parser + lazy loader on top of native vim.pack.
-- All specs (including dependencies) are merged into ONE vim.pack.add() call so
-- native vim.pack can install missing plugins in parallel at startup.
local build = require('zening.pack.build')
local loader = require('zening.pack.loader')
local searcher = require('zening.pack.searcher')
local spec = require('zening.pack.spec')
local state = require('zening.pack.state')
local triggers = require('zening.pack.triggers')
local util = require('zening.pack.util')

local M = {}

M.load = function(name, opts)
  return loader.load(name, opts)
end

---@param specs table[] List of specs (may contain nested spec lists)
function M.setup(specs)
  if state.did_setup then
    util.notify('pack.setup() already called', vim.log.levels.WARN)
    return
  end
  state.did_setup = true

  local raw_specs = spec.flatten(specs or {})
  spec.register(raw_specs)
  spec.build_module_map()

  local ordered = {}
  for _, rec in ipairs(state.records) do
    ordered[#ordered + 1] = rec
  end
  util.sort_records(ordered)

  local native_specs = {}
  for _, rec in ipairs(ordered) do
    native_specs[#native_specs + 1] = spec.to_native_spec(rec)
  end

  build.setup_build_hooks()

  if #native_specs > 0 then
    -- Single batch: native vim.pack installs missing plugins in parallel.
    local ok, err = pcall(vim.pack.add, native_specs, {
      confirm = false,
      load = function(plug_data)
        local n = plug_data.spec and plug_data.spec.name
        local rec = n and state.registry[n]
        if rec then
          rec.dir = plug_data.path
          if plug_data.path and vim.fn.isdirectory(plug_data.path) == 1 then
            rec.status = 'installed'
          end
        end
      end,
    })
    if not ok then
      util.notify('vim.pack.add failed: ' .. tostring(err))
    end
  end

  for _, rec in ipairs(state.records) do
    if rec.dir and vim.fn.isdirectory(rec.dir) == 1 then
      if rec.status ~= 'loaded' then
        rec.status = 'installed'
      end
    end
  end

  searcher.install()

  for _, rec in ipairs(ordered) do
    if rec.cond ~= nil then
      local cond = rec.cond
      if type(cond) == 'function' then
        local ok, res = pcall(cond, { path = rec.dir, spec = rec })
        cond = ok and res
      end
      rec._cond_result = cond and true or false
    else
      rec._cond_result = true
    end
  end

  for _, rec in ipairs(ordered) do
    if rec.status == 'installed' and rec._cond_result and rec.init then
      local ok, err = pcall(rec.init, { path = rec.dir, spec = rec })
      if not ok then
        util.notify(('init failed for %s: %s'):format(rec.name, tostring(err)))
      end
    end
  end

  for _, rec in ipairs(ordered) do
    if not rec.implicit and rec.lazy and rec.status == 'installed' and rec._cond_result then
      triggers.setup_triggers(rec)
    end
  end

  for _, rec in ipairs(ordered) do
    if not rec.implicit and not rec.lazy and rec.status == 'installed' and rec._cond_result then
      loader.load(rec.name, { cond_checked = true })
    end
  end
end

return M

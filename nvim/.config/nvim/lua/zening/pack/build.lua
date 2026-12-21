local state = require('zening.pack.state')
local util = require('zening.pack.util')

local M = {}

local function collect_rtp_dirs(rec, out, seen)
  if not rec or seen[rec.name] then
    return
  end
  seen[rec.name] = true
  if rec.dir and vim.fn.isdirectory(rec.dir) == 1 then
    out[#out + 1] = rec.dir
  end
  for _, dep_name in ipairs(rec.dependencies or {}) do
    collect_rtp_dirs(state.registry[dep_name], out, seen)
  end
end

local function run_build(rec)
  local build = rec.build
  if not build then
    return
  end
  local dirs = {}
  collect_rtp_dirs(rec, dirs, {})

  local old_rtp = vim.api.nvim_get_option_value('runtimepath', {})
  local old_path = package.path
  local current_rtp = vim.opt.runtimepath:get()
  for _, dir in ipairs(dirs) do
    if not vim.tbl_contains(current_rtp, dir) then
      vim.opt.runtimepath:append(dir)
    end
    for _, pat in ipairs({ '/lua/?.lua', '/lua/?/init.lua' }) do
      local entry = dir .. pat
      if not package.path:find(entry, 1, true) then
        package.path = package.path .. ';' .. entry
      end
    end
  end

  local steps = type(build) == 'table' and build or { build }
  for _, step in ipairs(steps) do
    local ok, err = true, nil
    if type(step) == 'function' then
      ok, err = pcall(step, { path = rec.dir, spec = rec })
    elseif type(step) == 'string' then
      if step:sub(1, 1) == ':' then
        ok, err = pcall(vim.cmd, step:sub(2))
      else
        local res = vim.system({ 'sh', '-c', step }, { cwd = rec.dir }):wait(120000)
        ok = res.code == 0
        err = res.stderr
      end
    end
    if not ok then
      util.notify(('build failed for %s: %s'):format(rec.name, tostring(err)))
      break
    end
  end

  vim.api.nvim_set_option_value('runtimepath', old_rtp, {})
  package.path = old_path
end

local function schedule_build(name)
  if state.scheduled_builds[name] then
    return
  end
  state.scheduled_builds[name] = true
  vim.schedule(function()
    state.scheduled_builds[name] = nil
    local rec = state.registry[name]
    if rec then
      run_build(rec)
    end
  end)
end

function M.setup_build_hooks()
  if state.build_hook_installed then
    return
  end
  local group = vim.api.nvim_create_augroup('zn_pack_build', { clear = true })
  vim.api.nvim_create_autocmd('PackChanged', {
    group = group,
    callback = function(ev)
      local d = ev.data
      if not d or (d.kind ~= 'install' and d.kind ~= 'update') then
        return
      end
      local name = d.spec and d.spec.name
      local rec = name and state.registry[name]
      if rec then
        if d.path then
          rec.dir = d.path
        end
        if rec.build then
          schedule_build(name)
        end
      end
    end,
  })
  state.build_hook_installed = true
end

return M

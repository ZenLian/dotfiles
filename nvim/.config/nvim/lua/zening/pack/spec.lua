local state = require('zening.pack.state')
local util = require('zening.pack.util')

local M = {}

--- Flatten nested spec lists into a flat list. Supports single specs (tables
--- with `[1]` string or `src`/`url`) and lists of specs (as returned by files
--- like `plugins/libs.lua` or `plugins/mini-ai.lua`).
---@param input table|string
---@param out? table
---@return table
function M.flatten(input, out)
  out = out or {}
  if type(input) == 'string' then
    out[#out + 1] = input
    return out
  end
  if type(input) ~= 'table' then
    util.notify('invalid spec item: ' .. vim.inspect(input), vim.log.levels.WARN)
    return out
  end
  if type(input[1]) == 'string' or type(input.src) == 'string' or type(input.url) == 'string' then
    out[#out + 1] = input
    return out
  end
  for _, item in ipairs(input) do
    M.flatten(item, out)
  end
  return out
end

local function normalize_spec(raw, implicit)
  if type(raw) == 'string' then
    raw = { raw }
  end
  if type(raw) ~= 'table' then
    return nil
  end

  local src = raw[1] or raw.src or raw.url
  if type(src) ~= 'string' or src == '' then
    return nil
  end

  local enabled = raw.enabled
  if type(enabled) == 'function' then
    local ok, res = pcall(enabled)
    enabled = ok and res
  end
  if enabled == false then
    return nil
  end

  local url = util.expand_src(src)
  local name = raw.name or raw.as or util.derive_name_from_src(src)

  local deps = raw.dependencies or {}
  if type(deps) == 'string' then
    deps = { deps }
  end
  local deps_raw = {}
  if type(deps) == 'table' then
    for _, dep in ipairs(deps) do
      deps_raw[#deps_raw + 1] = dep
    end
  end

  local lazy = raw.lazy
  if lazy == nil then
    lazy = raw.cmd ~= nil or raw.event ~= nil or raw.ft ~= nil or raw.keys ~= nil
  end

  local dir = util.plugin_dir(name)
  local status = vim.fn.isdirectory(dir) == 1 and 'installed' or 'missing'

  return {
    name = name,
    url = url,
    implicit = implicit == true,
    lazy = lazy and true or false,
    priority = tonumber(raw.priority) or 50,
    cmd = raw.cmd,
    event = raw.event,
    ft = raw.ft,
    pattern = raw.pattern,
    keys = raw.keys,
    opts = raw.opts,
    config = raw.config,
    init = raw.init,
    build = raw.build,
    main = raw.main,
    module = raw.module,
    cond = raw.cond,
    version = raw.version,
    sem_version = raw.sem_version,
    branch = raw.branch,
    tag = raw.tag,
    commit = raw.commit,
    deps_raw = deps_raw,
    dependencies = {},
    dir = dir,
    status = status,
    _key_entries = nil,
    _cmds = nil,
    _augroup_created = nil,
    _cond_result = true,
  }
end

--- Register normalized specs into state, expanding dependencies recursively.
---@param raw_specs table[]
function M.register(raw_specs)
  local records, registry = {}, {}
  state.records = records
  state.registry = registry
  state.module_map = {}

  for _, raw in ipairs(raw_specs) do
    local rec = normalize_spec(raw, false)
    if rec then
      if registry[rec.name] then
        util.notify(('duplicate spec for %s, ignoring later one'):format(rec.name), vim.log.levels.WARN)
      else
        registry[rec.name] = rec
        records[#records + 1] = rec
      end
    end
  end

  -- Expand dependencies recursively; implicit dependency-only specs are added
  -- to the registry so they are installed in the same native batch, but they
  -- never eager-load on their own.
  local i = 1
  while i <= #records do
    local rec = records[i]
    local seen_deps = {}
    for _, dep_raw in ipairs(rec.deps_raw) do
      local dep = normalize_spec(dep_raw, true)
      if dep then
        -- Match an existing explicit spec by URL first, then by derived name.
        -- e.g. dependency 'catppuccin/nvim' must resolve to the explicit spec
        -- named 'catppuccin' (whose URL is .../catppuccin/nvim), not 'nvim'.
        local target = nil
        for _, existing in ipairs(records) do
          if existing.url == dep.url then
            target = existing
            break
          end
        end
        target = target or registry[dep.name]
        if not target then
          target = dep
          registry[dep.name] = target
          records[#records + 1] = target
        end
        if not seen_deps[target.name] then
          seen_deps[target.name] = true
          rec.dependencies[#rec.dependencies + 1] = target.name
        end
      else
        util.notify(('invalid dependency in %s'):format(rec.name), vim.log.levels.WARN)
      end
    end
    rec.deps_raw = nil
    i = i + 1
  end
end

--- Convert an internal record to a native vim.pack.Spec.
---@param rec table
---@return table
function M.to_native_spec(rec)
  local version
  if rec.commit then
    version = rec.commit
  elseif rec.tag then
    version = rec.tag
  elseif rec.branch then
    version = rec.branch
  elseif rec.version ~= nil then
    if type(rec.version) == 'string' then
      local ok, range = pcall(vim.version.range, rec.version)
      version = ok and range or rec.version
    else
      version = rec.version
    end
  elseif rec.sem_version ~= nil then
    if type(rec.sem_version) == 'string' then
      local ok, range = pcall(vim.version.range, rec.sem_version)
      version = ok and range or rec.sem_version
    else
      version = rec.sem_version
    end
  end
  return {
    src = rec.url,
    name = rec.name,
    version = version,
  }
end

--- Build the module-name -> record map used by the require() searcher.
function M.build_module_map()
  local map = {}
  state.module_map = map
  local function add(key, rec)
    if type(key) == 'string' and key ~= '' and not map[key] then
      map[key] = rec
    end
  end
  for _, rec in ipairs(state.records) do
    local name = rec.name
    local base = name:gsub('%.nvim$', '')
    add(name, rec)
    add(name:gsub('%-', '_'), rec)
    add(base, rec)
    add(base:gsub('%-', '_'), rec)
    if type(rec.main) == 'string' then
      add(rec.main, rec)
    end
    if type(rec.module) == 'string' then
      add(rec.module, rec)
    end
  end
end

return M

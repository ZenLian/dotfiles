local M = {}

function M.notify(msg, level)
  vim.schedule(function()
    vim.notify('[pack] ' .. msg, level or vim.log.levels.ERROR)
  end)
end

function M.plugin_dir(name)
  return vim.fs.joinpath(vim.fn.stdpath('data'), 'site', 'pack', 'core', 'opt', name)
end

function M.derive_name_from_src(src)
  local trimmed = src:gsub('/+$', '')
  local base = trimmed:match('([^/]+)$') or trimmed
  return (base:gsub('%.git$', ''))
end

function M.expand_src(src)
  if src:match('^~') then
    return vim.fn.expand(src)
  end
  if src:match('^%w[%w+.-]*://') or src:match('^git@') or src:match('^/') then
    return src
  end
  return 'https://github.com/' .. src
end

function M.resolve_main(name, dir)
  local base = name:match('^(.+)%.nvim$') or name
  local candidates = { base }
  local underscored = base:gsub('%-', '_')
  if underscored ~= base then
    candidates[#candidates + 1] = underscored
  end
  if dir and dir ~= '' then
    local lua_dir = vim.fs.joinpath(dir, 'lua')
    for _, cand in ipairs(candidates) do
      if
        vim.uv.fs_stat(vim.fs.joinpath(lua_dir, cand, 'init.lua'))
        or vim.uv.fs_stat(vim.fs.joinpath(lua_dir, cand .. '.lua'))
      then
        return cand
      end
    end
  end
  return base
end

function M.sort_records(list)
  table.sort(list, function(a, b)
    if a.priority ~= b.priority then
      return a.priority > b.priority
    end
    return a.name < b.name
  end)
end

return M

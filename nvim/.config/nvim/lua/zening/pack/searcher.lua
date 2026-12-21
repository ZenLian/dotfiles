local state = require('zening.pack.state')

local M = {}

function M.install()
  if state.searcher then
    return
  end
  local searchers = package.loaders or package.searchers
  local function searcher(modname)
    local map = state.module_map
    local rec = map[modname] or map[modname:gsub('%-', '_')]
    if not rec then
      local head = modname:match('^([^.]+)')
      if head then
        rec = map[head] or map[head:gsub('%-', '_')]
      end
    end
    if rec and rec.status == 'installed' and (rec.lazy or rec.implicit) then
      require('zening.pack.loader').load(rec.name)
    end
    return nil
  end
  table.insert(searchers, 1, searcher)
  state.searcher = searcher
end

return M

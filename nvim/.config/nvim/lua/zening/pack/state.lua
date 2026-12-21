local M = {
  records = {}, -- ordered array of records
  registry = {}, -- name -> record
  module_map = {}, -- module name -> record (for require() trigger)
  scheduled_builds = {},
  did_setup = false,
  build_hook_installed = false,
  searcher = nil,
}

return M

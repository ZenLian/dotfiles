return {
  'arborist-ts/arborist.nvim',
  opts = {
    prefer_wasm = true,
    install_popular = true,
    ensure_installed = {
      'cmake',
      'markdown',
      'latex',
    },
  },
}

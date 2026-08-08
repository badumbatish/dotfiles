local function get_activity(opts)
  local dir = opts.workspace_dir or ''
  if dir:match('sammine') or dir:match('Sammine') then
    return 'coding my own compiler'
  end
  if dir:match('llvm') or dir:match('LLVM') or dir:match('mlir') or dir:match('MLIR') or dir:match('clang') or dir:match('Clang') then
    return 'hacking on LLVM'
  end
  return 'hacking on random stuff'
end

return {
  'vyfor/cord.nvim',
  event = "VeryLazy",
  build = ':Cord update',
  opts = {
    text = {
      default = get_activity,
      workspace = get_activity,
      editing = get_activity,
      viewing = get_activity,
      file_browser = get_activity,
      plugin_manager = get_activity,
      lsp = get_activity,
      docs = get_activity,
      vcs = get_activity,
      terminal = get_activity,
      dashboard = get_activity,
    },
    hooks = {
      post_activity = function(opts, activity)
        local text = get_activity(opts)
        activity.details = text
        activity.state = nil
      end,
    },
  },
}

local meta_configs = require 'meta_configs'
---@brief
---
--- https://mlir.llvm.org/docs/Tools/MLIRLSP/#tablegen-lsp-language-server--tblgen-lsp-server
---
--- The Language Server for the LLVM TableGen language
---
--- `tblgen-lsp-server` can be installed at the llvm-project repository (https://github.com/llvm/llvm-project)

local function get_command(root_dir)
  local cmd = { meta_configs.llvm_bin .. '/tblgen-lsp-server' }
  local db = root_dir and (root_dir .. '/build/tablegen_compile_commands.yml')
  if db and vim.uv.fs_stat(db) then
    table.insert(cmd, '--tablegen-compilation-database=' .. db)
  end

  return cmd
end

---@type vim.lsp.Config
return {
  -- A function so the database is looked up per project at server start, not once at nvim startup.
  cmd = function(dispatchers, config)
    return vim.lsp.rpc.start(get_command(config.root_dir), dispatchers, { cwd = config.cmd_cwd, env = config.cmd_env })
  end,
  filetypes = { 'tablegen'},
  root_markers = { 'tablegen_compile_commands.yml', '.git' },
}

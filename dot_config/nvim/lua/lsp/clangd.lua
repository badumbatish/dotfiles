local configs = require("meta_configs")
-- NixOS: home-manager's pinned clangd (configs.clangd_bin). Elsewhere: the
-- prebuilt LLVM's clangd, else whatever is on PATH.
local clangd_bin = configs.clangd_bin
if clangd_bin and vim.fn.executable(clangd_bin) ~= 1 then
  vim.notify(clangd_bin .. " missing (run hms); falling back to clangd from PATH", vim.log.levels.WARN)
  clangd_bin = nil
end
clangd_bin = clangd_bin
  or (configs.prebuilt_llvm_bin and (configs.prebuilt_llvm_bin .. "/clangd"))
  or "clangd"
---@brief
---
--- https://clangd.llvm.org/installation.html
---
--- - **NOTE:** Clang >= 11 is recommended! See [#23](https://github.com/neovim/nvim-lspconfig/issues/23).
--- - If `compile_commands.json` lives in a build directory, you should
---   symlink it to the root of your source tree.
---   ```
---   ln -s /path/to/myproject/build/compile_commands.json /path/to/myproject/
---   ```
--- - clangd relies on a [JSON compilation database](https://clang.llvm.org/docs/JSONCompilationDatabase.html)
---   specified as compile_commands.json, see https://clangd.llvm.org/installation#compile_commandsjson

-- https://clangd.llvm.org/extensions.html#switch-between-sourceheader
local function switch_source_header(bufnr, client)
  local method_name = 'textDocument/switchSourceHeader'
  ---@diagnostic disable-next-line:param-type-mismatch
  if not client or not client:supports_method(method_name) then
    return vim.notify(('method %s is not supported by any servers active on the current buffer'):format(method_name))
  end
  local params = vim.lsp.util.make_text_document_params(bufnr)
  ---@diagnostic disable-next-line:param-type-mismatch
  client:request(method_name, params, function(err, result)
    if err then
      error(tostring(err))
    end
    if not result then
      vim.notify('corresponding file cannot be determined')
      return
    end
    vim.cmd.edit(vim.uri_to_fname(result))
  end, bufnr)
end

local function symbol_info(bufnr, client)
  local method_name = 'textDocument/symbolInfo'
  ---@diagnostic disable-next-line:param-type-mismatch
  if not client or not client:supports_method(method_name) then
    return vim.notify('Clangd client not found', vim.log.levels.ERROR)
  end
  local win = vim.api.nvim_get_current_win()
  local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
  ---@diagnostic disable-next-line:param-type-mismatch
  client:request(method_name, params, function(err, res)
    if err or #res == 0 then
      -- Clangd always returns an error, there is no reason to parse it
      return
    end
    local container = string.format('container: %s', res[1].containerName) ---@type string
    local name = string.format('name: %s', res[1].name) ---@type string
    vim.lsp.util.open_floating_preview({ name, container }, '', {
      height = 2,
      width = math.max(string.len(name), string.len(container)),
      focusable = false,
      focus = false,
      title = 'Symbol Info',
    })
  end, bufnr)
end


local function detect_cuda_paths()
  if vim.fn.executable("nvcc") ~= 1 then
    return nil
  end

  -- Try to locate CUDA root via nvcc
  local handle = io.popen("nvcc --help 2>/dev/null | grep 'CUDA Toolkit' -m1")
  local out = handle and handle:read("*a") or ""
  if handle then handle:close() end

  -- Fallback: common CUDA roots
  local roots = {
    "/usr/local/cuda",
    "/opt/cuda",
    "/Developer/NVIDIA/CUDA", -- macOS old SDK
  }

  for _, r in ipairs(roots) do
    if vim.fn.isdirectory(r) == 1 then
      return r
    end
  end

  return nil
end

local cuda_root = detect_cuda_paths()
---@class ClangdInitializeResult: lsp.InitializeResult
---@field offsetEncoding? string

local default_cmd = (function()
  local c = { clangd_bin, "-j=3" }
  if clangd_bin ~= configs.clangd_bin then
    -- The pinned clangd already carries the query-driver globs; others need
    -- this so nix's clang wrapper can report its stdlib include paths.
    table.insert(c, "--query-driver=/nix/store/*/bin/clang*")
  end
  if cuda_root then
    table.insert(c, "--query-driver=" .. cuda_root .. "/bin/nvcc")
  end
  return c
end)()

-- Projects compiled with a prebuilt LLVM release toolchain
-- (~/Developer/LLVM-*-Linux-X64) only find libstdc++ inside the llvm-dev FHS
-- env; clangd-fhs runs that toolchain's clangd in there. Decided per project
-- from the compiler in its compile_commands.json, so any repo (llvm-project,
-- iree, triton, ...) gets whichever clangd matches how it is actually built.
local fhs_clangd = vim.fn.expand("~/.local/bin/clangd-fhs")

---@return string? toolchain root if root's compile DB uses a prebuilt toolchain
local function prebuilt_toolchain(root)
  if not root then return nil end
  -- Same lookup as clangd: nearest ancestor holding compile_commands.json,
  -- directly or in build/. root_dir is often a subdir (e.g. llvm/ has its own
  -- .clang-format), so walking up matters.
  local dirs = { root }
  for p in vim.fs.parents(root) do table.insert(dirs, p) end
  for _, dir in ipairs(dirs) do
    for _, rel in ipairs({ "/compile_commands.json", "/build/compile_commands.json" }) do
      local f = io.open(dir .. rel, "r")
      if f then
        -- First entry is enough: one project, one compiler. Don't slurp 20MB.
        local head = f:read(16384) or ""
        f:close()
        local tc = head:match('"(/[^"%s]-/LLVM%-[^/"%s]+%-Linux%-X64)/bin/clang')
        if tc and vim.fn.executable(tc .. "/bin/clangd") == 1 then
          return tc
        end
        return nil
      end
    end
  end
  return nil
end

---@type vim.lsp.Config
return {
  cmd = function(dispatchers, config)
    local c, env = default_cmd, config.cmd_env
    local tc = prebuilt_toolchain(config.root_dir)
    if tc and vim.fn.executable(fhs_clangd) == 1 then
      c = { fhs_clangd, "-j=3" }
      env = vim.tbl_extend("force", env or {}, { CLANGD_TOOLCHAIN = tc })
    end
    return vim.lsp.rpc.start(c, dispatchers, { cwd = config.cmd_cwd, env = env })
  end,
  filetypes = { 'c', 'cpp', 'objc', 'objcpp', 'cuda' },
  root_markers = {
    '.clangd',
    '.clang-tidy',
    '.clang-format',
    'compile_commands.json',
    'compile_flags.txt',
    'configure.ac', -- AutoTools
    '.git',
  },
  capabilities = {
    textDocument = {
      completion = {
        editsNearCursor = true,
      },
    },
    offsetEncoding = { 'utf-8', 'utf-16' },
  },
  ---@param init_result ClangdInitializeResult
  on_init = function(client, init_result)
    if init_result.offsetEncoding then
      client.offset_encoding = init_result.offsetEncoding
    end
    if cuda_root then
      client.config.settings = client.config.settings or {}
      client.config.settings.fallbackFlags = {
        "-I" .. cuda_root .. "/include",
      }
    end
  end,
  on_attach = function(client, bufnr)
    -- Kill older clangd clients for the same root to prevent orphaned processes
    for _, other in ipairs(vim.lsp.get_clients({ name = "clangd" })) do
      if other.id ~= client.id and other.root_dir == client.root_dir then
        other:stop()
      end
    end

    vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdSwitchSourceHeader', function()
      switch_source_header(bufnr, client)
    end, { desc = 'Switch between source/header' })

    vim.api.nvim_buf_create_user_command(bufnr, 'LspClangdShowSymbolInfo', function()
      symbol_info(bufnr, client)
    end, { desc = 'Show symbol info' })
  end,
}

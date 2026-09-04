---@brief
---
--- https://github.com/withered-magic/starpls
---
--- `starpls` is an LSP implementation for Starlark. Installation instructions can be found in the project's README.
---
--- Note: starpls shells out to Bazel to resolve external repos (`@rules_cc//...`),
--- so it will start a Bazel server for the workspace root. It finds `bazel` on
--- $PATH by itself; `--bazel_path` is pinned below only so a GUI-launched nvim
--- that never sourced the nix profile still finds it. The path used is the
--- ~/.nix-profile symlink, which is stable across home-manager rebuilds.

local function bazel_path()
  local exe = vim.fn.exepath('bazelisk')
  if exe == '' then exe = vim.fn.exepath('bazel') end
  if exe == '' then return nil end
  return exe
end

local cmd = { 'starpls', 'server' }

local bazel = bazel_path()
if bazel then
  table.insert(cmd, '--bazel_path=' .. bazel)
end

-- Completions for `//foo:bar` labels in deps/srcs.
table.insert(cmd, '--experimental_enable_label_completions')
-- Type/attr info on `ctx.attr.*` inside rule implementation functions.
table.insert(cmd, '--experimental_infer_ctx_attributes')

---@type vim.lsp.Config
return {
  cmd = cmd,
  filetypes = { 'bzl' },
  root_markers = { 'WORKSPACE', 'WORKSPACE.bazel', 'MODULE.bazel', 'BUILD.bazel' },
}

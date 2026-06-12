---@brief
---
--- https://gleam.run/
---
--- A language server for Gleam Programming Language, included in the
--- `gleam` binary itself (`gleam lsp`).

---@type vim.lsp.Config
return {
  cmd = { 'gleam', 'lsp' },
  filetypes = { 'gleam' },
  root_markers = { 'gleam.toml', '.git' },
}

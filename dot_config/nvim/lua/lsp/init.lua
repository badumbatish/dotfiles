-- Configure K to show hover with border (Neovim 0.11+)
vim.keymap.set("n", "K", function()
  vim.lsp.buf.hover({ border = "rounded" })
end, { desc = "LSP hover with border" })

local language_servers = {
  "lua_ls",
  "pylsp",
  "clangd", "tblgen_lsp_server", "mlir_lsp_server",
  "cir_lsp_server",
  "fortls",
  "gleam",
  "esbonio",
  "cmake-language-server",
  "rust_analyzer",
  "jsonls",
  "hls",
  "starpls",
  "jdtls",
  "nixd",
}
vim.lsp.log.set_level(vim.log.levels.ERROR)

for _, name in ipairs(language_servers) do
  local ok, config = pcall(require, "lsp." .. name)
  if ok then
    vim.lsp.enable(name, false)         -- reset default
    vim.lsp.config[name] = config -- register override
  end
  vim.lsp.enable(name, true)            -- now apply
end

-- vim.lsp.enable("clangd")

-- vim.lsp.enable('rust_analyzer')



--- AUTO COMMANDS
vim.api.nvim_create_autocmd("VimLeavePre", {
  callback = function()
    for _, c in ipairs(vim.lsp.get_clients()) do
      local pid = c.rpc and c.rpc.pid
      pcall(vim.lsp.stop_client, c.id, true)
      if pid then pcall(vim.uv.kill, pid, "sigkill") end
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  callback = function(args)
    -- vim.lsp.buf.format({
    --     async = false,
    --     bufnr = args.buf,
    --     timeout_ms = 1000,
    -- })
  end,
})

--- KEY MAPS

vim.keymap.set("n", "<leader>c", function()
  vim.cmd("LspClangdSwitchSourceHeader")
end, { desc = "Open matching source file in current buffer" })

vim.keymap.set("n", "gd", vim.lsp.buf.definition, { noremap = true, silent = true, desc = "Go to identifier's implementation" })

vim.keymap.set("n", "<leader>lr", vim.lsp.buf.rename,
  { noremap = true, silent = true, desc = "Rename an identifier" })


vim.keymap.set('n', '<leader>lt', vim.lsp.buf.typehierarchy,
  { desc = "View type hierarchy" })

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
  "kotlin_lsp",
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

vim.keymap.set("n", "<leader>la", vim.lsp.buf.code_action,
  { noremap = true, silent = true, desc = "Code action" })


vim.keymap.set('n', '<leader>lt', vim.lsp.buf.typehierarchy,
  { desc = "View type hierarchy" })

vim.api.nvim_create_user_command('LspLog', function()
  local log = vim.lsp.log.get_filename()
  for _, tp in ipairs(vim.api.nvim_list_tabpages()) do
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tp)) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.api.nvim_buf_get_name(buf) == log then
        vim.api.nvim_set_current_tabpage(tp)
        vim.api.nvim_set_current_win(win)
        return
      end
    end
  end
  vim.cmd('tabnew ' .. log)
end, {})

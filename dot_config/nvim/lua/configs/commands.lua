vim.api.nvim_create_user_command("Format", function()
  vim.lsp.buf.format { async = true }
end, {})


vim.api.nvim_create_user_command("SetClipboardSSH", function()
  vim.g.clipboard = 'osc52'
  print("I just ran `vim.g.clipboard = 'osc52'` for you")
end, {})

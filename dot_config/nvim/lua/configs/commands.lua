vim.api.nvim_create_user_command("Format", function()
  vim.lsp.buf.format { async = true }
end, {})

vim.api.nvim_create_user_command("Re", function()
  vim.cmd("qa!")
  vim.fn.system({ "nvim", "." })
end, {})


vim.api.nvim_create_user_command("Format", function()
  vim.lsp.buf.format { async = true }
end, {})


vim.api.nvim_create_user_command("SetClipboardSSH", function()
  local function paste()
    return {
      vim.fn.split(vim.fn.getreg(""), "\n"),
      vim.fn.getregtype(""),
    }
  end

  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = require("vim.ui.clipboard.osc52").copy("+"),
      ["*"] = require("vim.ui.clipboard.osc52").copy("*"),
    },
    paste = {
      ["+"] = paste,
      ["*"] = paste,
    },
  }
  print("Set up ssh copy & paste")
end, {})

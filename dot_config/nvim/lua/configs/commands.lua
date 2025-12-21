vim.api.nvim_create_user_command("Format", function()
  vim.lsp.buf.format { async = true }
end, {})


vim.api.nvim_create_user_command("SetClipboardSSH", function()
  vim.g.clipboard = {
    name = 'OSC 52',
    copy = {
      ['+'] = require('vim.ui.clipboard.osc52').copy('+'),
      ['*'] = require('vim.ui.clipboard.osc52').copy('*'),
    },
    paste = {
      ['+'] = require('vim.ui.clipboard.osc52').paste('+'),
      ['*'] = require('vim.ui.clipboard.osc52').paste('*'),
    },
  }
  if vim.env.TMUX ~= nil then
    local copy = {'tmux', 'load-buffer', '-w', '-'}
    local paste = {'bash', '-c', 'tmux refresh-client -l && sleep 0.05 && tmux save-buffer -'}
    vim.g.clipboard = {
      name = 'tmux',
      copy = {
        ['+'] = copy,
        ['*'] = copy,
      },
      paste = {
        ['+'] = paste,
        ['*'] = paste,
      },
      cache_enabled = 0,
    }
  end
  print("Set up ssh copy & paste")
end, {})

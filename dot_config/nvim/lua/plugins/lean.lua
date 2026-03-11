return {
  'Julian/lean.nvim',
  event = { 'BufReadPre *.lean', 'BufNewFile *.lean' },
  dependencies = {
    'nvim-lua/plenary.nvim',
  },
  opts = {
    lsp = {},
    mappings = true,
    infoview = {
      autoopen = true,
    },
  },
  keys = {
    { '<leader>o', function() require('lean.infoview').toggle() end, desc = 'Lean infoview toggle' },
  },
}

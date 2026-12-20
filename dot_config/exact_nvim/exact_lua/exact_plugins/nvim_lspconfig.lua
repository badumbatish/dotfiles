return {
  {
    "neovim/nvim-lspconfig",
  },
  {
    "hasansujon786/nvim-navbuddy",
    event = "LspAttach",
    dependencies = {
      "SmiteshP/nvim-navic",
      "MunifTanjim/nui.nvim"
    },
    opts = {
      lsp = { auto_attach = true },
      window = {
        border = "rounded", -- "rounded", "double", "solid", "none"
        -- or an array with eight chars building up the border in a clockwise fashion
        -- starting with the top-left corner. eg: { "╔", "═" ,"╗", "║", "╝", "═", "╚", "║" }.
        size = "95%",     -- Or table format example: { height = "40%", width = "100%"}
        position = "50%", -- Or table format example: { row = "100%", col = "0%"}
        scrolloff = nil,  -- scrolloff value within navbuddy window
        sections = {
          left = {
            size = "10%",
            border = nil, -- You can set border style for each section individually as well.
          },
          mid = {
            size = "20%",
            border = nil,
          },
          right = {
            -- No size option for right most section. It fills to
            -- remaining area.
            border = nil,
            preview = "leaf", -- Right section can show previews too.
            -- Options: "leaf", "always" or "never"
          }
        },
      },
    },
    config = function(_, opts)
      local navbuddy = require("nvim-navbuddy")
      navbuddy.setup(opts)
      -- auto_attach only sees clients that attach after setup; pick up the
      -- client whose LspAttach event triggered this lazy-load
      for _, client in ipairs(vim.lsp.get_clients()) do
        if client.server_capabilities.documentSymbolProvider then
          for buf in pairs(client.attached_buffers) do
            pcall(navbuddy.attach, client, buf)
          end
        end
      end
    end,
  },
}

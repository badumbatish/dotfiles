return {
  {
    "badumbatish/brt.nvim",
    event = "VeryLazy",
    -- local checkout (lazy `dev.path`); comment these two out to use the GitHub release
    dir = "~/Developer/nvim_proj/brt.nvim",
    dev = true,
    dependencies = {
      "ibhagwan/fzf-lua", -- add fzf-lua as a dependency
      "kkharji/sqlite.lua"
    },
    -- @t
    config = function()
      local brt = require("brt")
      brt.setup()
    end
  }
}

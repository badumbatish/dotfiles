-- Arm preview mode (split into the right-hand window, following the cursor)
-- whenever the tree is focused. Neo-tree disposes it itself when the tree
-- loses focus, and `open` reverts it before opening a file, so this only
-- needs to (re)arm it on entry.
local function try_arm_preview(retries)
  vim.defer_fn(function()
    local preview = require("neo-tree.sources.common.preview")
    if preview.is_active() then
      return
    end
    local state = require("neo-tree.sources.manager").get_state("filesystem")
    if not state or state.winid ~= vim.api.nvim_get_current_win() then
      return
    end
    -- the tree renders async after the window opens; retry until it exists
    if not (state.tree and state.tree:get_node()) then
      if retries > 0 then
        try_arm_preview(retries - 1)
      end
      return
    end
    state.config = { use_float = false }
    preview.toggle(state)
  end, 50)
end

local function arm_preview()
  try_arm_preview(10)
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  lazy = false, -- neo-tree lazily loads itself; needed for `nvim <dir>` hijack
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons",
    "MunifTanjim/nui.nvim",
  },
  keys = {
    { "<leader>w", "<cmd>Neotree toggle reveal<cr>", desc = "File tree (toggle)" },
    { "-", "<cmd>Neotree reveal<cr>", desc = "File tree (reveal current file)" },
  },
  opts = {
    event_handlers = {
      -- refocusing the tree (window hop, tab switch back)
      { event = "neo_tree_buffer_enter", handler = arm_preview },
      -- first open (`nvim <dir>` hijack, <leader>w, -)
      { event = "neo_tree_window_after_open", handler = arm_preview },
    },
    filesystem = {
      follow_current_file = { enabled = true },
      filtered_items = {
        hide_gitignored = true,
        hide_dotfiles = false,
      },
      -- `nvim <dir>` opens the tree sidebar (oil is disabled)
      hijack_netrw_behavior = "open_default",
      window = {
        mappings = {
          -- like oil's smart_select: expand directories, open files in a new tab
          ["l"] = function(state)
            local node = state.tree:get_node()
            local commands = require("neo-tree.sources.filesystem.commands")
            if node and node.type == "directory" then
              commands.open(state)
            else
              local tree_win = state.winid
              commands.open_tabnew(state)
              -- open_file refocuses the editor window before :tabnew, which
              -- makes it the origin tab's remembered window; put the tree
              -- back so returning to that tab lands on the node we left
              local new_win = vim.api.nvim_get_current_win()
              if new_win ~= tree_win and vim.api.nvim_win_is_valid(tree_win) then
                vim.api.nvim_set_current_win(tree_win)
                vim.api.nvim_set_current_win(new_win)
              end
            end
          end,
          ["h"] = "close_node",
        },
      },
    },
    window = {
      width = 34,
      mappings = {
        -- window hops, matching the oil buffer setup
        ["<C-h>"] = { function() vim.cmd("wincmd h") end },
        ["<C-j>"] = { function() vim.cmd("wincmd j") end },
        ["<C-k>"] = { function() vim.cmd("wincmd k") end },
        ["<C-l>"] = { function() vim.cmd("wincmd l") end },
      },
    },
  },
}

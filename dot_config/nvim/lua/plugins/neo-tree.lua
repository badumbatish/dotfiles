-- Preview mode: while the tree is focused, the file under the cursor is shown
-- in the editor window (a temporary buffer swap, reverted on leaving).
--
-- This drives neo-tree's preview directly instead of using its toggle, so the
-- decision is made from the current state on every relevant event rather than
-- armed once and left to follow the cursor. Only readable files are ever
-- previewed. Neo-tree itself would also "preview" directories as directory
-- buffers, which is the root of two bugs: entering one re-triggers the netrw
-- hijack, and on `nvim <dir>` the root node's buffer is the very one the
-- hijack is about to delete, taking the editor window down with it.
local function sync_preview()
  local preview = require("neo-tree.sources.common.preview")
  local state = require("neo-tree.sources.manager").get_state("filesystem")
  local focused = state and state.winid == vim.api.nvim_get_current_win()
  local node = focused and state.tree and state.tree:get_node()
  local previewable = node and node.type == "file" and vim.fn.filereadable(node.path) == 1
  if previewable then
    -- neo-tree previews into an existing non-tree window and warns when
    -- there is none (tree alone in the tab, or every other window is a
    -- terminal/quickfix)
    local _, only_tree = require("neo-tree.utils").get_appropriate_window(state)
    previewable = not only_tree
  end
  if previewable then
    state.config = { use_float = false }
    preview.show(state)
  else
    preview.hide()
  end
end

-- the events fire inside autocmds / mid-render; decide once things settle
local schedule_sync_preview = vim.schedule_wrap(sync_preview)

-- Revert the preview the moment the tree loses focus, not on the next tick:
-- when the tree window is being closed the swap has to be undone before the
-- editor window is entered.
local function hide_preview()
  require("neo-tree.sources.common.preview").hide()
end

-- Window hop out of the tree. The preview is a temporary buffer swap that
-- neo-tree reverts as soon as the tree loses focus, so hopping into the
-- preview window would land on whatever buffer it held before (an empty one
-- after `nvim <dir>`). When the hop targets the preview window, dispose the
-- preview and open the previewed file there for real instead.
local function hop(direction)
  local preview = require("neo-tree.sources.common.preview")
  local target = vim.fn.win_getid(vim.fn.winnr(direction))
  if target == 0 or target == vim.api.nvim_get_current_win() then
    return
  end
  if preview.is_active() and vim.w[target].neo_tree_preview == 1 then
    local bufnr = vim.api.nvim_win_get_buf(target)
    preview.hide()
    if vim.fn.filereadable(vim.api.nvim_buf_get_name(bufnr)) == 1 then
      vim.api.nvim_win_set_buf(target, bufnr)
      vim.bo[bufnr].buflisted = true
    end
  end
  vim.api.nvim_set_current_win(target)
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
    { "-", "<cmd>Neotree toggle reveal<cr>", desc = "File tree (toggle, reveal current file)" },
  },
  opts = {
    event_handlers = {
      -- tree focused (first open, window hop, tab switch back)
      { event = "neo_tree_buffer_enter", handler = schedule_sync_preview },
      -- tree (re)drawn: the first render lands after the window is focused
      { event = "after_render", handler = schedule_sync_preview },
      { event = "vim_cursor_moved", handler = schedule_sync_preview },
      -- leaving the tree (window hop, :q on the tree, picker taking focus)
      { event = "neo_tree_buffer_leave", handler = hide_preview },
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
        ["<C-h>"] = { function() hop("h") end },
        ["<C-j>"] = { function() hop("j") end },
        ["<C-k>"] = { function() hop("k") end },
        ["<C-l>"] = { function() hop("l") end },
        -- same keys as the global buffer-path yanks, but for the node under the cursor
        ["<leader>yf"] = {
          function(state)
            local node = state.tree:get_node()
            if node then require("utils").yank_full_file(node:get_id()) end
          end,
          desc = "Copy full path of node",
        },
        ["<leader>yr"] = {
          function(state)
            local node = state.tree:get_node()
            if node then require("utils").yank_rel_file(node:get_id()) end
          end,
          desc = "Copy relative path of node",
        },
      },
    },
  },
}

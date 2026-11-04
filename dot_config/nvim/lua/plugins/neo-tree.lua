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
    -- neo-tree previews into an existing non-tree window and warns when
    -- there is none (tree alone in the tab after :q on the last file, or
    -- every other window is a terminal/quickfix). Nothing to preview into,
    -- so stay quiet and leave the preview off.
    local _, only_tree = require("neo-tree.utils").get_appropriate_window(state)
    if only_tree then
      return
    end
    state.config = { use_float = false }
    preview.toggle(state)
  end, 50)
end

local function arm_preview()
  try_arm_preview(10)
end

-- Revert the preview the moment the tree loses focus. Neo-tree only disposes
-- it on the next CursorMoved, which is too late when the tree window is
-- closed: with the cursor on the root node the editor window holds a
-- directory buffer, and entering that re-triggers the netrw hijack, which
-- reopens the tree (so quitting took two presses).
local function disarm_preview()
  local preview = require("neo-tree.sources.common.preview")
  if preview.is_active() then
    preview.hide()
  end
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
    -- only keep real files: a directory node previews as a directory buffer
    -- (opening it would re-trigger the netrw hijack) and message rows like
    -- "(n hidden items)" preview as a buffer for a path that does not exist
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
    { "-", "<cmd>Neotree reveal<cr>", desc = "File tree (reveal current file)" },
  },
  opts = {
    event_handlers = {
      -- refocusing the tree (window hop, tab switch back)
      { event = "neo_tree_buffer_enter", handler = arm_preview },
      -- first open (`nvim <dir>` hijack, <leader>w, -)
      { event = "neo_tree_window_after_open", handler = arm_preview },
      -- leaving the tree (window hop, :q on the tree, picker taking focus)
      { event = "neo_tree_buffer_leave", handler = disarm_preview },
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

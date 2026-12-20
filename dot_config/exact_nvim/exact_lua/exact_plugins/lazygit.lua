-- nvim v0.8.0
--
-- lazygit runs in a floating terminal. Floats aren't part of the split layout,
-- so <C-hjkl> can never navigate *to* it. Instead:
--   <leader>lg       toggle: open / re-show / focus / hide the lazygit float
--   <Esc>            (inside lazygit) hide the float, back to your code;
--                    lazygit keeps running, <leader>lg brings it back as-is
--   <C-h/j/k/l>      (inside lazygit) passed to lazygit: panel navigation,
--                    <C-h> = lazygit's "back" (see lazygit keybinding config
--                    in ~/.config/home-manager/modules/common/git.nix)

local FILETYPE = "lazygit"

local function find_lazygit_win()
  for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(w)].filetype == FILETYPE then
      return w
    end
  end
end

local function hidden_lazygit_buf()
  -- LAZYGIT_BUFFER is the global lazygit.nvim keeps for its terminal buffer
  local buf = LAZYGIT_BUFFER
  if buf and vim.api.nvim_buf_is_valid(buf) and vim.fn.bufwinid(buf) == -1 then
    return buf
  end
end

-- Same geometry lazygit.nvim uses for its own float
local function float_opts()
  local scale = vim.g.lazygit_floating_window_scaling_factor or 0.9
  local height = math.ceil(vim.o.lines * scale) - 1
  local width = math.ceil(vim.o.columns * scale)
  return {
    relative = "editor",
    style = "minimal",
    width = width,
    height = height,
    row = math.ceil(vim.o.lines - height) / 2,
    col = math.ceil(vim.o.columns - width) / 2,
    border = vim.g.lazygit_floating_window_border_chars,
  }
end

local function focus(win)
  vim.api.nvim_set_current_win(win)
  vim.cmd("startinsert")
end

local function hide(win)
  vim.api.nvim_win_hide(win) -- buffer has bufhidden=hide, so lazygit keeps running
end

local function toggle()
  local win = find_lazygit_win()
  if win then
    if win == vim.api.nvim_get_current_win() then hide(win) else focus(win) end
    return
  end
  local buf = hidden_lazygit_buf()
  if buf then
    focus(vim.api.nvim_open_win(buf, true, float_opts()))
  else
    vim.cmd("LazyGit")
  end
end

local function set_terminal_keymaps(buf)
  local function map(lhs, rhs)
    vim.keymap.set("t", lhs, rhs, { buffer = buf, nowait = true, silent = true })
  end
  -- overrides the global `tnoremap <esc>`; <C-hjkl> are left unmapped so
  -- they reach lazygit
  map("<Esc>", function() hide(vim.api.nvim_get_current_win()) end)
end

return {
  "kdheepak/lazygit.nvim",
  lazy = true,
  cmd = {
    "LazyGit",
    "LazyGitConfig",
    "LazyGitCurrentFile",
    "LazyGitFilter",
    "LazyGitFilterCurrentFile",
  },
  -- optional for floating window border decoration
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  init = function()
    vim.api.nvim_create_autocmd("FileType", {
      pattern = FILETYPE,
      callback = function(ev) set_terminal_keymaps(ev.buf) end,
    })
  end,
  -- setting the keybinding for LazyGit with 'keys' is recommended in
  -- order to load the plugin when the command is run for the first time
  keys = {
    { "<leader>lg", toggle, desc = "LazyGit (toggle)" },
  },
}

vim.opt.hlsearch = true
vim.opt.mouse = "a"

vim.cmd("set clipboard+=unnamedplus")
vim.opt.relativenumber = true
vim.opt.number         = true

vim.opt.scrolloff      = 10
vim.opt.tabstop        = 8
vim.opt.softtabstop    = 4
vim.opt.shiftwidth     = 2
vim.opt.expandtab      = true
vim.opt.incsearch      = true
vim.opt.termguicolors  = true
vim.opt.background     = "dark"
vim.opt.spell          = false
vim.opt.jumpoptions = "stack,view"
vim.opt.syntax         = "on"
vim.opt.fixendofline   = false

vim.api.nvim_set_hl(0, 'QuickFixLine', { link = 'CursorLine' })
vim.diagnostic.config({
    virtual_text = true,
})

-- snippet for thicker vertical and horizontal separators with the new global statusline
vim.opt.fillchars = {
  horiz = '━',
  horizup = '┻',
  horizdown = '┳',
  vert = '┃',
  vertleft  = '┫',
  vertright = '┣',
  verthoriz = '╋',
}
-- Enable autoread
vim.o.autoread = true

if vim.env.SSH_TTY then
  -- vim.opt.clipboard:append("unnamedplus")
  local function paste()
    return vim.split(vim.fn.getreg(""), "\n")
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
end
-- Check if file has changed on disk
--
--
--vim
vim.api.nvim_create_autocmd({ "FocusGained" }, {
    pattern = "*",
    callback = function()
        if vim.fn.mode() ~= "c" then
            vim.cmd("checktime")
        end
    end
})
-- Notification after file change
-- vim.api.nvim_create_autocmd("FileChangedShellPost", {
--     pattern = "*",
--     callback = function()
--         vim.print({
--             "File changed on disk. Buffer reloaded.",}
--         , false, {})
--     end
-- })
-- Highlighting spaces
-- local match_id = nil
--
-- vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost" }, {
--   pattern = "*",
--   callback = function()
--     vim.cmd("highlight ExtraSpaces ctermbg=red guibg=red")
--     if match_id then
--       pcall(vim.fn.matchdelete, match_id)
--     end
--     match_id = vim.fn.matchadd("ExtraSpaces", [[\(\S\)\s\{2}\(\S\)]])
--   end,
-- })

--- Open file at the last position it was edited earlier
vim.api.nvim_create_autocmd("BufReadPost", {
    callback = function()
        local mark = vim.api.nvim_buf_get_mark(0, '"')
        if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(0) then
            vim.api.nvim_win_set_cursor(0, mark)
        end
    end,
})

-- highlight yanks (skip huge regions: highlighting 100k+ lines costs ~100ms per yank/delete)
vim.api.nvim_create_autocmd('TextYankPost', {
    pattern  = '*',
    callback = function()
        if #vim.v.event.regcontents < 5000 then
            vim.hl.on_yank { timeout = 300 }
        end
    end
})

-- Remove hl search when enter Insert
vim.api.nvim_create_autocmd({ "InsertEnter", "CmdlineEnter" }, {
    desc = "Remove hl search when enter Insert",
    callback = vim.schedule_wrap(function()
        vim.cmd.nohlsearch()
    end),
})

-- Show cursor line only in active window
local cursorGrp = vim.api.nvim_create_augroup('CursorLine', { clear = true })
vim.api.nvim_create_autocmd({ 'InsertLeave', 'WinEnter' }, {
  pattern = '*',
  command = 'set cursorline',
  group = cursorGrp,
})
vim.api.nvim_create_autocmd({ 'InsertEnter', 'WinLeave' }, { pattern = '*', command = 'set nocursorline', group = cursorGrp })


--

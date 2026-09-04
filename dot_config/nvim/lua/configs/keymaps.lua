local utils = require("utils")

local opts = { noremap = true, silent = true }


-- Shorten function name
local keymap = vim.keymap.set

--Remap space as leader key
keymap("", "<Space>", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)
keymap("n", "vb", "vib", { remap = true })
keymap("n", "vB", "vaB", { remap = true })
keymap("v", "<", "<gv", { noremap = true, silent = true, desc = "Persistent backwards tab #1" })
keymap("v", "<BS>", "<gv", { noremap = true, silent = true, desc = "Persistent backwards tab #2" })
keymap("v", ">", ">gv", { noremap = true, silent = true, desc = "Persistent forwards tab #1" })
keymap("v", "<Tab>", ">gv", { noremap = true, silent = true, desc = "Persistent forwards tab #2" })


keymap("n", "<C-u>", "8k", { noremap = true, silent = true, desc = "Scroll up 8 lines" })
keymap("n", "<C-d>", "8j", { noremap = true, silent = true, desc = "Scroll down 8 lines" })

keymap("n", "<S-l>", "<cmd>tabnext<CR>", { noremap = true, silent = true, desc = "Go to tab on the right" })
keymap("n", "<S-h>", "<cmd>tabprevious<CR>", { noremap = true, silent = true, desc = "Go to tab on the left" })
keymap("n", "gs", "g<Tab>", { noremap = true, silent = true, desc = "Swap to last accessed tab" })

keymap("n", "<leader>s", "<cmd>w<CR>", { noremap = true, silent = true, desc = "Save buffer" })
keymap("n", "<leader>S", "<cmd>w<CR>", { noremap = true, silent = true, desc = "Save buffer" })
keymap("n", "<leader>e", ":e!<CR>", { noremap = true, silent = true, desc = "Reload buffer from disk (discard changes)" })
keymap("n", "<leader>m", ":Format<CR>", { noremap = true, silent = true, desc = "Format code" })
keymap("n", "zz", ":qa!<CR>", opts)
keymap("n", "<leader>n", ":Navbuddy<CR>", opts)


vim.keymap.set("n", "<leader>x", function()
  local file = vim.fn.expand("%:p")
  if file ~= "" then
    vim.fn.system({ "chmod", "+x", file })
    print("Made executable: " .. file)
  end
end, { desc = "Make current file executable" })

-- Smart quickfix navigation: jump to item if only 1, otherwise cnext/cprev with cycling
-- Step through loclist (preferred if present) or quickfix.
-- direction: "next" or "prev"
local function step_list(direction)
  local lists = {
    { get = function() return vim.fn.getloclist(0, { idx = 0, size = 0 }) end,
      seed = "ll 1", next = "lnext", prev = "lprev", first = "lfirst", last = "llast" },
    { get = function() return vim.fn.getqflist({ idx = 0, size = 0 }) end,
      seed = "cc 1", next = "cnext", prev = "cprev", first = "cfirst", last = "clast" },
  }
  for _, l in ipairs(lists) do
    local info = l.get()
    if info.size > 0 then
      if info.idx == 0 then
        vim.cmd(l.seed)
      else
        local cmd = direction == "next" and l.next or l.prev
        local wrap = direction == "next" and l.first or l.last
        local ok = pcall(vim.cmd, cmd)
        if not ok then vim.cmd(wrap) end
      end
      return
    end
  end
end

keymap("n", "n", function() step_list("next") end, opts)
keymap("n", "m", function() step_list("prev") end, opts)

vim.keymap.set("x", "<leader>lr", function()
  local selected = utils.extract_vis_text()
  vim.print("Selected text : " .. selected)

  local selected_escaped = utils.jasmine_escape(selected)
  vim.print("escaped text : " .. selected_escaped)

  local change = vim.fn.input({ prompt = "Mass change: ", default = selected })

  vim.print("change: " .. change)

  local change_escape = utils.jasmine_escape(change)
  vim.cmd("!fd  --type f . | xargs sd " .. "\"" .. selected_escaped .. "\" \"" .. change_escape .. "\"")
end, { desc = "Mass rename of string" })

vim.keymap.set("n", "cp", function()
  local next = vim.fn.search("(")
  if next ~= 0 then
    vim.api.nvim_feedkeys("lcw", "n", true)
  end
end)
-- QUICKLY EXIT TERMINAL MODE
vim.cmd("tnoremap <esc> <C-\\><C-N>")

local put_text_in_dir = function (dir, filename, selected_text)
  
    vim.fn.mkdir(dir, "p")

    local full_path = dir .. "/" .. filename

    -- Write to file
    local f = io.open(full_path, "w")

    if f then
      f:write(selected_text .. "\n")
      f:close()
      return full_path
    else
      print("Failed to write to file: " .. full_path)
      return
    end
end
vim.keymap.set("n", "<leader>ps", function()
  -- Prompt for filename
  vim.ui.input({ prompt = "Scratch filename (under scratch/): " }, function(fname)
    if not fname or fname == "" then
      print("Aborted: No filename given.")
      return
    end

    local full_path = put_text_in_dir("scratch", fname, vim.fn.getreg('+'))
    -- Open the file in a new buffer
    vim.cmd("tabedit " .. full_path)
  end)
end, { desc = "Paste current selection to the scratch/ folder" })

vim.keymap.set("n", "<leader>pl", function()
  -- Prompt for filename
  vim.ui.input({ prompt = "Log filename (under log/): " }, function(fname)
    if not fname or fname == "" then
      print("Aborted: No filename given.")
      return
    end

    local full_path = put_text_in_dir("log", fname, vim.fn.getreg('+'))
    -- Open the file in a new buffer
    vim.cmd("tabedit " .. full_path)
  end)
end, { desc = "Paste current selection to the log/ folder" })

-- <leader>ph: paste the system clipboard to a file on an ssh host.
-- fzf #1 picks a Host from ~/.ssh/config (the same hosts sesh offers as
-- ssh://), fzf #2 picks a starting dir from the remote's shared sesh_dirs
-- list, then a filename prompt decides where the clipboard lands.
local ssh_opts = "-o BatchMode=yes -o ConnectTimeout=5 -o RemoteCommand=none"

local function ssh_config_hosts()
  local hosts = {}
  local config = vim.fn.expand("~/.ssh/config")
  if vim.fn.filereadable(config) == 0 then
    return hosts
  end
  for line in io.lines(config) do
    local names = line:match("^%s*[Hh]ost%s+(.*)")
    if names then
      for name in names:gmatch("%S+") do
        -- Skip wildcard patterns, they are not connectable hosts
        if not name:find("[*?!]") then
          table.insert(hosts, name)
        end
      end
    end
  end
  return hosts
end

-- Quote for the shell on the far side of ssh
local function remote_quote(s)
  return "'" .. s:gsub("'", [['\'']]) .. "'"
end

-- Same dir list sesh shows when opening an ssh:// session: the shared
-- sesh_dirs script, with a bare find for machines without these dotfiles
local remote_list_cmd = "if [ -x ~/.local/bin/sesh_dirs ]; then ~/.local/bin/sesh_dirs;"
    .. " else find ~/projects ~/Developer/*/ -maxdepth 1 -type d 2>/dev/null; fi"

local function paste_clipboard_to_host(host, dir)
  vim.ui.input({ prompt = "Filename on " .. host .. ":" .. dir .. " : " }, function(fname)
    if not fname or fname == "" then
      print("Aborted: No filename given.")
      return
    end

    local text = vim.fn.getreg('+')
    if not text:match("\n$") then
      text = text .. "\n"
    end

    local remote_path = dir:gsub("/$", "") .. "/" .. fname
    local mkdir_and_write = "mkdir -p " .. remote_quote(dir)
        .. " && cat > " .. remote_quote(remote_path)
    local cmd = { "ssh" }
    for opt in ssh_opts:gmatch("%S+") do
      table.insert(cmd, opt)
    end
    table.insert(cmd, host)
    table.insert(cmd, mkdir_and_write)

    vim.system(cmd, { stdin = text }, function(out)
      vim.schedule(function()
        if out.code == 0 then
          vim.notify("Pasted clipboard to " .. host .. ":" .. remote_path)
        else
          vim.notify("Paste to " .. host .. " failed: " .. (out.stderr or "unknown error"),
            vim.log.levels.ERROR)
        end
      end)
    end)
  end)
end

vim.keymap.set("n", "<leader>ph", function()
  local hosts = ssh_config_hosts()
  if #hosts == 0 then
    vim.notify("No connectable hosts found in ~/.ssh/config", vim.log.levels.WARN)
    return
  end

  local fzf = require("fzf-lua")
  fzf.fzf_exec(hosts, {
    prompt = "Paste to host> ",
    actions = {
      ["default"] = function(selected)
        local host = selected[1]
        if not host then return end
        vim.schedule(function()
          fzf.fzf_exec("ssh " .. ssh_opts .. " " .. vim.fn.shellescape(host) .. " "
            .. vim.fn.shellescape(remote_list_cmd) .. " | tr -d '\\r'", {
            prompt = "Dir on " .. host .. "> ",
            actions = {
              ["default"] = function(dir_selected)
                local dir = dir_selected[1]
                if not dir then return end
                vim.schedule(function()
                  paste_clipboard_to_host(host, dir)
                end)
              end,
            },
          })
        end)
      end,
    },
  })
end, { desc = "Paste clipboard to a dir on an ssh host" })

vim.keymap.set("x", "<leader>ys", function()
  -- Prompt for filename
  vim.ui.input({ prompt = "Scratch filename (under scratch/): " }, function(fname)
    if not fname or fname == "" then
      print("Aborted: No filename given.")
      return
    end

    local full_path = put_text_in_dir("scratch", fname, utils.extract_vis_text())

    -- Open the file in a new buffer
    if full_path then
      vim.cmd("tabedit " .. full_path)
    end
  end)
end, { desc = "Yank current selection to the scratch/ folder" })

vim.keymap.set("x", "<leader>yl", function()
  -- Prompt for filename
  vim.ui.input({ prompt = "Log filename (under log/): " }, function(fname)
    if not fname or fname == "" then
      print("Aborted: No filename given.")
      return
    end

    local full_path = put_text_in_dir("log", fname, utils.extract_vis_text())
    -- Open the file in a new buffer
    vim.cmd("tabedit " .. full_path)
  end)
end, { desc = "Paste current selection to the log/ folder" })

vim.keymap.set("n", "qq", function()
  local pos = vim.api.nvim_win_get_cursor(0)
  local item = {
    filename = vim.api.nvim_buf_get_name(0),
    lnum = pos[1],
    col = pos[2] + 1,
    text = vim.fn.getline("."),
  }

  vim.fn.setqflist({}, 'a', { items = { item } })
  vim.notify(string.format("Added %s:%d to quickfix", item.filename, item.lnum))
end, { desc = "Add current cursor location to quickfix list" })

vim.keymap.set("n", "?", "gcc", { remap = true, desc = "Toggle comment on current line" })
vim.keymap.set("v", "?", "gc", { remap = true, desc = "Toggle comment on selection" })

vim.keymap.set('n', '<leader>yc', utils.yank_for_conditional_break,
  { desc = 'Set up conditional breakpoint for a variable' })
vim.keymap.set('n', '<leader>yf', utils.yank_full_file, { desc = 'Copy full path of current buffer to clipboard' })
vim.keymap.set('n', '<leader>yr', utils.yank_rel_file,
  { desc = 'Copy relative path to the current nvim dir of current buffer to clipboard' })
vim.keymap.set('n', '<leader>yl', utils.yank_file_with_location,
  { desc = 'Copy full path of current buffer to clipboard' })
vim.keymap.set('n', '<leader>yg', utils.yank_all_in_buffer, { desc = 'Yank whole file and restore cursor position' })
vim.keymap.set('n', '<leader>ya', utils.yank_all_in_buffer, { desc = 'Yank whole file and restore cursor position' })
vim.keymap.set('n', '<leader>va', 'ggVG', { desc = "Select everything in file" })
vim.keymap.set('t', '<leader>gx',
  function()
    vim.cmd("stopinsert")
    vim.schedule(utils.jump_to_file)
  end, { desc = 'Jump to a file via terminal' })
-- THIS IS FOR DEBUGGING
-- vim.keymap.set('n', '<Leader>5', function() require('dap').continue() end)
-- vim.keymap.set('n', '<Leader>6', function() require('dap').terminate() end)
-- vim.keymap.set('n', '<Leader>7', function() require('dap').step_over() end)
-- vim.keymap.set('n', '<Leader>8', function() require('dap').step_into() end)
-- vim.keymap.set('n', '<Leader>9', function() require('dap').step_out() end)
--
-- vim.keymap.set('n', '<Leader>b', function() require('dap').toggle_breakpoint() end)
-- vim.keymap.set('n', '<Leader>B', function() require('dap').set_breakpoint() end)
-- vim.keymap.set('n', '<Leader>lp',
--     function() require('dap').set_breakpoint(nil, nil, vim.fn.input('Log point message: ')) end)
-- vim.keymap.set('n', '<Leader>dr', function() require('dap').repl.open() end)
-- vim.keymap.set('n', '<Leader>dl', function() require('dap').run_last() end)
-- vim.keymap.set({ 'n', 'v' }, '<Leader>dh', function()
--     require('dap.ui.widgets').hover()
-- end)
-- vim.keymap.set({ 'n', 'v' }, '<Leader>dp', function()
--     require('dap.ui.widgets').preview()
-- end)
-- vim.keymap.set('n', '<Leader>df', function()
--     local widgets = require('dap.ui.widgets')
--     widgets.centered_float(widgets.frames)
-- end)
-- vim.keymap.set('n', '<Leader>ds', function()
--     local widgets = require('dap.ui.widgets')
--     widgets.centered_float(widgets.scopes)
-- end)

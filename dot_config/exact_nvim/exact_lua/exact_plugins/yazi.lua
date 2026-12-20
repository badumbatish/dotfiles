local preview_on = false

local function set_preview(callback)
  if preview_on == false then
    callback()
  end
end
return
{
  'stevearc/oil.nvim',
  -- disabled while trying neo-tree as the sole explorer; flip back to re-enable
  enabled = false,
  ---@module 'oil'
  ---@type oil.SetupOpts
  opts = {},
  -- Optional dependencies
  -- dependencies = { { "echasnovski/mini.icons", opts = {} } },
  dependencies = { "nvim-tree/nvim-web-devicons" }, -- use if you prefer nvim-web-devicons
  -- Lazy loading is not recommended because it is very tricky to make it work correctly in all situations.

  lazy = false,
  config = function()
    local oil = require("oil")
    local actions = require("oil.actions")
    local function smart_select()
      local entry = oil.get_cursor_entry()
      if entry and entry.type == "directory" then
        actions.select.callback()
      else
        actions.select.callback({ tab = true })
      end
    end


    local function parse_output(result)
      local ret = {}
      if result.code == 0 then
        for line in vim.gsplit(result.stdout, "\n", { plain = true, trimempty = true }) do
          line = line:gsub("/$", "")
          ret[line] = true
        end
      end
      return ret
    end

    local function new_git_status()
      return setmetatable({}, {
        __index = function(self, key)
          local pending = { ignored = {}, tracked = {} }
          rawset(self, key, pending)

          vim.system(
            { "git", "ls-files", "--ignored", "--exclude-standard", "--others", "--directory" },
            { cwd = key, text = true },
            function(result)
              pending.ignored = parse_output(result)
            end
          )
          vim.system({ "git", "ls-tree", "HEAD", "--name-only" }, {
            cwd = key,
            text = true,
          }, function(result)
            pending.tracked = parse_output(result)
          end)

          return pending
        end,
      })
    end
    local git_status = new_git_status()

    -- Clear git status cache on refresh
    local refresh = require("oil.actions").refresh
    local orig_refresh = refresh.callback
    refresh.callback = function(...)
      git_status = new_git_status()
      orig_refresh(...)
    end

    vim.api.nvim_create_autocmd("User", {
      pattern = "OilEnter",
      callback = vim.schedule_wrap(function(args)
        if vim.api.nvim_get_current_buf() ~= args.data.buf or not oil.get_cursor_entry() then
          return
        end
        -- Skip if preview window is already open in this tab
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          if vim.wo[win].previewwindow then
            return
          end
        end
        oil.open_preview({ split = "botright" })
        vim.schedule(function()
          local target = math.floor(vim.o.columns * 0.75)
          vim.cmd("vertical resize " .. target)
          vim.cmd("wincmd p")
        end)
      end),
    })

    require("oil").setup({
      columns = {
        "icon",
        -- "permissions",
        -- "size",
        -- "mtime",
      },
      -- Keymaps in oil buffer. Can be any value that `vim.keymap.set` accepts OR a table of keymap
      -- options with a `callback` (e.g. { callback = function() ... end, desc = "", mode = "n" })
      -- Additionally, if it is a string that matches "actions.<name>",
      -- it will use the mapping at require("oil.actions").<name>
      -- Set to `false` to remove a keymap
      -- See :help oil-actions for a list of all available actions
      keymaps = {
        ["-"] = { "actions.parent", mode = "n" },
        ["h"] = { "actions.parent", mode = "n" },
        ["<CR>"] = { callback = smart_select },
        ["l"] = { callback = smart_select },
        -- Window navigation with Ctrl+hjkl
        ["<C-h>"] = { callback = function() vim.cmd("wincmd h") end, desc = "Move to left window" },
        ["<C-j>"] = { callback = function() vim.cmd("wincmd j") end, desc = "Move to bottom window" },
        ["<C-k>"] = { callback = function() vim.cmd("wincmd k") end, desc = "Move to top window" },
        ["<C-l>"] = { callback = function() vim.cmd("wincmd l") end, desc = "Move to right window" },
      },

      view_options = {
        is_hidden_file = function(name, bufnr)
          local dir = require("oil").get_current_dir(bufnr)
          local is_dotfile = vim.startswith(name, ".") and name ~= ".."
          -- if no local directory (e.g. for ssh connections), just hide dotfiles
          if not dir then
            return is_dotfile
          end
          -- dotfiles are considered hidden unless tracked
          if is_dotfile then
            return not git_status[dir].tracked[name]
          else
            -- Check if file is gitignored
            return git_status[dir].ignored[name]
          end
        end,
      }

    })
  end
}

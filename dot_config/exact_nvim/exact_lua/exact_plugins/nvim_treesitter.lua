return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").setup()

      -- Enable highlighting + indent per-buffer, auto-installing the parser
      -- on demand (replaces the old `auto_install = true`).
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(args)
          local bufnr = args.buf
          local ft = args.match
          if ft == "oil" or ft == "neo-tree" then return end

          -- Big-file guard: parsing/highlighting huge buffers stalls the
          -- editor for seconds; fall back to no highlighting at all.
          local max_size = 2 * 1024 * 1024 -- 2MB
          local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(bufnr))
          if stat and stat.size > max_size then
            vim.bo[bufnr].syntax = ""
            return
          end

          local lang = vim.treesitter.language.get_lang(ft)
          if not lang then return end

          local cfg = require("nvim-treesitter.config")
          local installed = cfg.get_installed("parsers")
          local have = vim.tbl_contains(installed, lang)

          local function start()
            pcall(vim.treesitter.start, bufnr, lang)
            vim.bo[bufnr].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            -- Disable Vim's syntax engine on TS-enabled buffers to avoid
            -- running two highlighters in parallel (typing/scroll lag).
            vim.bo[bufnr].syntax = ""
          end

          if have then
            start()
          else
            if not vim.tbl_contains(cfg.get_available(), lang) then return end
            require("nvim-treesitter").install({ lang }):await(function()
              vim.schedule(function()
                if vim.api.nvim_buf_is_valid(bufnr) then start() end
              end)
            end)
          end
        end,
      })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    config = function()
      require("nvim-treesitter-textobjects").setup({
        select = {
          lookahead = true,
          selection_modes = {
            ["@parameter.outer"] = "v",  -- charwise
            ["@function.outer"] = "V",   -- linewise
            ["@class.outer"] = "<c-v>",  -- blockwise
          },
          include_surrounding_whitespace = true,
        },
      })

      local select_to = function(query, group)
        return function()
          require("nvim-treesitter-textobjects.select").select_textobject(query, group or "textobjects")
        end
      end
      vim.keymap.set({ "x", "o" }, "af", select_to("@function.outer"))
      vim.keymap.set({ "x", "o" }, "if", select_to("@function.inner"))
      vim.keymap.set({ "x", "o" }, "ac", select_to("@class.outer"))
      vim.keymap.set({ "x", "o" }, "ic", select_to("@class.inner"),
        { desc = "Select inner part of a class region" })
      vim.keymap.set({ "x", "o" }, "as", select_to("@local.scope", "locals"),
        { desc = "Select language scope" })
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter-context",
    event = { "BufReadPost", "BufNewFile" },
    config = function()
      require("treesitter-context").setup()
      vim.keymap.set("n", "[c", function()
        require("treesitter-context").go_to_context(vim.v.count1)
      end, { silent = true, desc = "Jump to 1 layer of context" })
      require("treesitter-context").enable()
    end,
  },
}

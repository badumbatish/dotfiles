vim.api.nvim_create_user_command("Format", function()
  vim.lsp.buf.format { async = true }
end, {})

-- Auto-cleanup on startup: truncate LSP log and remove stale swap files
vim.api.nvim_create_autocmd("VimEnter", {
  callback = function()
    local max_log_bytes = 10 * 1024 * 1024 -- 10MB
    local swap_max_age_days = 7

    -- Truncate LSP log if it exceeds threshold
    local lsp_log = vim.fn.stdpath("state") .. "/lsp.log"
    local log_stat = vim.uv.fs_stat(lsp_log)
    if log_stat and log_stat.size > max_log_bytes then
      local f = io.open(lsp_log, "w")
      if f then f:close() end
      vim.notify(string.format("Truncated lsp.log (was %dMB)", log_stat.size / 1024 / 1024), vim.log.levels.INFO)
    end

    -- Remove swap files older than N days
    local swap_dir = vim.fn.stdpath("state") .. "/swap"
    local now = os.time()
    local cutoff = now - (swap_max_age_days * 86400)
    local handle = vim.uv.fs_scandir(swap_dir)
    if handle then
      local removed = 0
      while true do
        local name, typ = vim.uv.fs_scandir_next(handle)
        if not name then break end
        if typ == "file" then
          local path = swap_dir .. "/" .. name
          local stat = vim.uv.fs_stat(path)
          if stat and stat.mtime.sec < cutoff then
            vim.uv.fs_unlink(path)
            removed = removed + 1
          end
        end
      end
      if removed > 0 then
        vim.notify(string.format("Cleaned up %d stale swap files (>%dd old)", removed, swap_max_age_days), vim.log.levels.INFO)
      end
    end
  end,
})

vim.api.nvim_create_user_command("Re", function()
  vim.cmd("qa!")
  vim.fn.system({ "nvim", "." })
end, {})


-- Ctrl-h support for lazygit's spatial panel navigation.
-- Pairs with ~/.config/home-manager/modules/common/lazygit-nav.nix; delete both
-- files to revert.
--
-- A terminal sends Ctrl-h as 0x08, which lazygit can't tell apart from
-- Backspace. In the lazygit buffer, re-encode it as CSI-u so lazygit sees a
-- real <ctrl+h>. Ctrl-j/k/l already arrive intact and need no translation.

local CSI_U = {
  ["<C-h>"] = "\27[104;5u",
}

local function send_csi_u(buf)
  for lhs, seq in pairs(CSI_U) do
    vim.keymap.set("t", lhs, function()
      vim.api.nvim_chan_send(vim.bo[buf].channel, seq)
    end, { buffer = buf, nowait = true, silent = true, desc = "lazygit: send " .. lhs .. " as CSI-u" })
  end
end

-- Registered directly, not via a lazy.nvim `init`: lazy merges specs for the
-- same plugin by *replacing* init, which would drop lazygit.lua's keymaps.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("lazygit_nav", { clear = true }),
  pattern = "lazygit",
  callback = function(ev) send_csi_u(ev.buf) end,
})

return {}

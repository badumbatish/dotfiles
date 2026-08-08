vim.loader.enable()
vim.g.mapleader = " "
vim.g.have_nerd_font = true
local nix_sqlite = vim.fn.expand("~/.nix-profile/lib/libsqlite3.so")
if vim.fn.filereadable(nix_sqlite) == 1 then
    vim.g.sqlite_clib_path = nix_sqlite
end

vim.cmd("filetype plugin on")

require("configs")
require("lsp")
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
-- hey!
vim.opt.rtp:prepend(lazypath)

vim.cmd('source ~/.config/nvim/vimrc')
require('lazy').setup({
    { import = 'plugins' }
}, {
    dev = {
        path = '~/Developer/nvim_proj',
    },
    performance = {
        rtp = {
            disabled_plugins = {
                "gzip",
                "netrwPlugin",
                "tarPlugin",
                "tohtml",
                "tutor",
                "zipPlugin",
            },
        },
    },
})

vim.opt.cursorline = true
vim.opt.cursorlineopt = "number"

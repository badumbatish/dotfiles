-- Folding is handled by nvim-ufo (za/zo/zc) with its own async
-- treesitter/indent providers. Do NOT set foldmethod=expr globally:
-- an expr foldexpr is evaluated per line on load, which makes huge
-- files take seconds to open (measured 869ms -> 73ms on a 100MB log).
vim.opt.foldlevel = 99

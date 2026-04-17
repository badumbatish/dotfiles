-- Conceal rules: display \alpha as α, \beta as β, etc.

local greek = {
  -- Lowercase
  { "alpha",   "α" }, { "beta",    "β" }, { "gamma",   "γ" },
  { "delta",   "δ" }, { "epsilon", "ε" }, { "zeta",    "ζ" },
  { "eta",     "η" }, { "theta",   "θ" }, { "iota",    "ι" },
  { "kappa",   "κ" }, { "lambda",  "λ" }, { "mu",      "μ" },
  { "nu",      "ν" }, { "xi",      "ξ" }, { "pi",      "π" },
  { "rho",     "ρ" }, { "sigma",   "σ" }, { "tau",     "τ" },
  { "upsilon", "υ" }, { "phi",     "φ" }, { "chi",     "χ" },
  { "psi",     "ψ" }, { "omega",   "ω" },
  -- Uppercase
  { "Alpha",   "Α" }, { "Beta",    "Β" }, { "Gamma",   "Γ" },
  { "Delta",   "Δ" }, { "Epsilon", "Ε" }, { "Zeta",    "Ζ" },
  { "Eta",     "Η" }, { "Theta",   "Θ" }, { "Iota",    "Ι" },
  { "Kappa",   "Κ" }, { "Lambda",  "Λ" }, { "Mu",      "Μ" },
  { "Nu",      "Ν" }, { "Xi",      "Ξ" }, { "Pi",      "Π" },
  { "Rho",     "Ρ" }, { "Sigma",   "Σ" }, { "Tau",     "Τ" },
  { "Upsilon", "Υ" }, { "Phi",     "Φ" }, { "Chi",     "Χ" },
  { "Psi",     "Ψ" }, { "Omega",   "Ω" },
}

vim.api.nvim_create_autocmd("BufNew", {
  pattern = "*",
  callback = function(args)
    if vim.b[args.buf].greek_conceal_added then return end
    vim.b[args.buf].greek_conceal_added = true
    vim.api.nvim_buf_call(args.buf, function()
      for _, pair in ipairs(greek) do
        vim.fn.matchadd("Conceal", [[\\\]] .. pair[1], 10, -1, { conceal = pair[2] })
      end
    end)
  end,
})

-- Show concealed text normally on the cursor line (so you can still edit it)
vim.opt.conceallevel = 2
vim.opt.concealcursor = ""

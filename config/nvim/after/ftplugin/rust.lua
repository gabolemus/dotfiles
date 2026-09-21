dofile(vim.fn.stdpath("config") .. "/after/ftplugin/default.lua")

vim.opt_local.ruler = true
vim.opt.colorcolumn = "80"

-- Enable folds
-- vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
-- vim.wo[0][0].foldmethod = "expr"

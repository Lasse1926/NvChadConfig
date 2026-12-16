local autocmd = vim.api.nvim_create_autocmd

-- Vimwiki: allow custom folds (read by vimwiki when it loads)
vim.g.vimwiki_folding = "custom"

-- Markdown / vimwiki heading folds
autocmd("FileType", {
  pattern = { "markdown", "vimwiki" },
  callback = function()
    vim.opt_local.foldmethod = "expr"
    vim.opt_local.foldexpr = "v:lua.require'custom.markdown_folds'.foldexpr(v:lnum)"
    vim.opt_local.foldlevel = 99
    vim.opt_local.foldenable = true
  end,
})

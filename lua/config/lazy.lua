-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system {
    "git",
    "clone",
    "--filter=blob:none",
    "--branch=stable",
    "https://github.com/folke/lazy.nvim.git",
    lazypath,
  }
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup {
  spec = {
    { import = "themes" }, -- lua/themes/*.lua: colorschemes only
    { import = "plugins" }, -- lua/plugins/*.lua: one file per plugin/topic
    { import = "plugins.lang" }, -- lua/plugins/lang/*.lua: language-specific
  },
  install = { colorscheme = { "eldritch", "habamax" } },
  change_detection = { notify = false },
  performance = {
    rtp = {
      disabled_plugins = { "gzip", "netrwPlugin", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
    },
  },
}

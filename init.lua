-- Leader must be set before any keymap or plugin is loaded.
vim.g.mapleader = " "
-- Space alone does nothing, so a slow <leader> never moves the cursor.
vim.keymap.set({ "n", "x" }, "<Space>", "<Nop>")

require "config.options"
require "config.keymaps"
require "config.autocmds"
require "config.lazy"
require("config.colorscheme").setup()

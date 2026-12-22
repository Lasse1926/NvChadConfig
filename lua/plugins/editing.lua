-- Text editing helpers.
return {
  -- ys/cs/ds: add, change, delete surrounding pairs
  {
    "kylechui/nvim-surround",
    version = "^4.0.0",
    event = "VeryLazy",
    opts = {},
  },

  -- Auto-close and auto-rename HTML/JSX tags (uses treesitter)
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "javascript", "javascriptreact", "typescript", "typescriptreact" },
    opts = {},
  },

  -- Markdown tables (:TableModeToggle); corner char set in after/ftplugin/markdown
  {
    "dhruvasagar/vim-table-mode",
    cmd = { "TableModeToggle", "TableModeEnable", "Tableize" },
    keys = { { "<leader>tm", desc = "Table mode | Toggle" } }, -- plugin's own default map
    init = function()
      -- || in a table body gives |===|===|, see lua/custom/table_rows.lua
      vim.g.table_mode_fillchar = "="
    end,
  },
}

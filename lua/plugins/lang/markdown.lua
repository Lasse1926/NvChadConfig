-- Markdown / writing.
return {
  -- In-buffer rendering; full config in lua/custom/render_markdown.lua
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown", "vimwiki" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    config = function()
      require "custom.render_markdown"
      -- |===|===| rows as separators; :TableToBr joins multi-line cells with <br>
      require("custom.table_rows").setup_render()
      vim.api.nvim_create_user_command("TableToBr", function()
        require("custom.table_rows").to_br()
      end, { desc = "Table | Join multi-line cells with <br> for export" })
    end,
  },

  -- Pandoc export; config in lua/custom/pandoc.lua
  {
    "aspeddro/pandoc.nvim",
    ft = "markdown",
    config = function()
      require "custom.pandoc"
    end,
  },

  -- Prose mode (soft wrap, etc.): :Pencil / :PencilSoft / :PencilOff
  {
    "reedes/vim-pencil",
    cmd = { "Pencil", "PencilSoft", "PencilHard", "PencilOff", "PencilToggle" },
  },

  -- Live HTML/markdown preview in the browser: :LivePreview start
  {
    "brianhuster/live-preview.nvim",
    cmd = "LivePreview",
    dependencies = { "ibhagwan/fzf-lua" },
  },
}

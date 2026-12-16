-- Notes: orgmode (lua/custom/org/), vimwiki (lua/custom/vimwiki.lua),
-- flashcards.
return {
  {
    "nvim-orgmode/orgmode",
    event = "VeryLazy",
    ft = "org",
    config = function()
      require("custom.org.orgmode").setup()
      -- File shortcuts (<leader>ow, op, oR, ob, os) and the org file picker
      require("custom.orgfiles").setup_keymaps()
      vim.keymap.set("n", "<leader>of", function() require("custom.orgfiles").pick() end, { desc = "Org | Find org files" })
    end,
  },

  {
    "vimwiki/vimwiki",
    event = "BufReadPre",
    ft = "vimwiki",
    cmd = { "VimwikiIndex", "VimwikiMakeDiaryNote" },
    keys = { "<leader>ww", "<leader>wt" },
    init = function()
      -- Set before vimwiki loads. Machine-specific wikis can override this in
      -- lua/custom/local.lua (gitignored).
      vim.g.vimwiki_list = {
        { path = "~/vimwiki/", syntax = "markdown", ext = "md" },
      }
      pcall(require, "custom.local")
    end,
    config = function()
      require("custom.vimwiki").setup()
    end,
  },

  {
    "Lasse1926/nvim-flashcard-windows",
    cmd = "Flashcard",
    opts = {
      decks_dir = vim.fn.stdpath "data" .. "/flashcard/decks",
      new_cards_per_day = 20,
      picker = nil, -- nil=auto | "snacks" | "telescope" | "select" | function
      keymaps = {
        reveal = "<Space>",
        again = "1",
        hard = "2",
        good = "3",
        easy = "4",
        quit = "q",
      },
      window = { width = 0.5, height = 0.4, border = "rounded" },
    },
  },
}

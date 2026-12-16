-- Git: gitsigns (signs, hunks, branch for the statusline), neogit (UI),
-- diffview (diff/merge views, used by neogit).
return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signs = {
        delete = { text = "󰍵" },
        changedelete = { text = "󱕖" },
      },
    },
    keys = {
      { "<leader>gd", function() require("gitsigns").diffthis() end, desc = "Git | Diffthis" },
      { "<leader>gh", function() require("gitsigns").preview_hunk_inline() end, desc = "Git | Preview hunk inline" },
    },
  },
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
  },
  {
    "NeogitOrg/neogit",
    cmd = "Neogit",
    dependencies = { "nvim-lua/plenary.nvim", "sindrets/diffview.nvim", "ibhagwan/fzf-lua" },
    opts = {
      integrations = { diffview = true, telescope = false, fzf_lua = true },
    },
    keys = {
      { "<leader>gg", "<cmd>Neogit<CR>", desc = "Git | Neogit" },
    },
  },
}

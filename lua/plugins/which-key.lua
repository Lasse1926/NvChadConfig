-- Popup listing the keys that can follow a prefix (e.g. after <leader>).
return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  opts = {
    spec = {
      { "<leader>c", group = "Code" },
      { "<leader>d", group = "Debug" },
      { "<leader>f", group = "Find" },
      { "<leader>g", group = "Git" },
      { "<leader>l", group = "Spell" },
      { "<leader>o", group = "Org" },
      { "<leader>p", group = "Pick" },
      { "<leader>r", group = "Rename / numbers" },
      { "<leader>t", group = "Theme / table" },
      { "<leader>w", group = "Workspace / wiki" },
      { "<leader>y", group = "Copy path" },
    },
  },
  keys = {
    { "<leader>?", function() require("which-key").show { global = false } end, desc = "Keys | Buffer-local keymaps" },
    { "<leader>wK", "<cmd>WhichKey<CR>", desc = "Keys | All keymaps" },
  },
}

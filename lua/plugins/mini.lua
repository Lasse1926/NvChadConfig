-- mini.nvim modules, each installed as its own small plugin.
-- (mini.statusline has its own file: statusline.lua)
return {
  -- File icons for oil, the snacks explorer, render-markdown, fzf-lua.
  {
    "nvim-mini/mini.icons",
    version = "*",
    lazy = false,
    config = function()
      require("mini.icons").setup()
      -- Plugins that ask for nvim-web-devicons get mini.icons instead.
      MiniIcons.mock_nvim_web_devicons()
    end,
  },

  -- Auto-close brackets and quotes (replaces nvim-autopairs).
  {
    "nvim-mini/mini.pairs",
    version = "*",
    event = "InsertEnter",
    opts = {},
  },
}

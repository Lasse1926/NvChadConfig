return {
  {
    "DiaWolf",
    dir = "~/Programming/nvim_plugins/DiaWolf.nvim",
    ft = "plantuml",
    opts = {
        plantuml_jar = "C:/Users/mokel/.local/bin/plantuml.jar",
    },
  },
  {
    "Lasse1926/nvim-flashcard-windows",
    cmd = "Flashcard",
    opts = {
      decks_dir = vim.fn.stdpath("data") .. "/flashcard/decks",
      new_cards_per_day = 20,
      picker = nil, -- nil=auto | "snacks" | "telescope" | "select" | function
      keymaps = {
        reveal = "<Space>",
        again  = "1",
        hard   = "2",
        good   = "3",
        easy   = "4",
        quit   = "q",
      },
      window = { width = 0.5, height = 0.4, border = "rounded" },
    },
  },
  {
    'nvim-java/nvim-java',
    config = function()
      require('java').setup()
      vim.lsp.enable('jdtls')
    end,
  },
  {
    "aspeddro/pandoc.nvim",
    ft = "markdown",
    config = function()
      require("configs.pandoc")
    end,
  },
  {'sindrets/diffview.nvim',
  },
  {
    "NeogitOrg/neogit",
    lazy = true,
    dependencies = {
      "sindrets/diffview.nvim",
      "ibhagwan/fzf-lua",
    },
    cmd = "Neogit",
    opts = {
      integrations = { diffview = true, telescope = false, fzf_lua = true },
    },
    keys = {
      { "<leader>gg", "<cmd>Neogit<cr>", desc = "Show Neogit UI" }
    }
  },
  {'prettier/vim-prettier',
  },
  {'dhruvasagar/vim-table-mode',
  },
  { 'nvim-mini/mini.nvim', version = '*' },
  {
    'MeanderingProgrammer/render-markdown.nvim',
    dependencies = {
      'nvim-treesitter/nvim-treesitter',
      'nvim-mini/mini.nvim',
    },
    config = function()
      require('configs.render_markdown')
    end,
  },
  {
    "vimwiki/vimwiki",

    keys = {
      "<leader>ww",
      "<leader>wt",
    },
    cmd = { "VimWikiIndex", "VimWikiMakeDiaryNote" },
    event = "BufReadPre",
    ft = { "vimwiki" },

    init = function()
      vim.g.vimwiki_list = {
        {
          path = "~/vimwiki/",
          syntax = "markdown",
          ext = "md",
        },
      }
      pcall(require, "configs.local")
    end,

    config = function()
      local wiki = require("configs.vimwiki")
      wiki.setup()
    end,
  },
  {
    'nvim-orgmode/orgmode',
    event = 'VeryLazy',
    -- config: lua/configs/org/orgmode.lua, capture templates: lua/configs/org/capture.lua
    config = function()
      require('configs.org.orgmode').setup()
    end,
  },
  {
    'mrcjkb/rustaceanvim',
    version = '^6', -- Recommended
    lazy = false, -- This plugin is already lazy
  },
  {
    'mfussenegger/nvim-dap',
    lazy = false;
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = {
      "mfussenegger/nvim-dap",
      "nvim-neotest/nvim-nio",
    },

    config = function()
      require("configs.dap")
    end,

    lazy = false;
  },
  -- {
  --   "stevearc/conform.nvim",
  --   -- event = 'BufWritePre', -- uncomment for format on save
  --   opts = require "configs.conform",
  -- },
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  {
    "reedes/vim-pencil",
  },
  {
    "junegunn/goyo.vim",
  },
  {
    "junegunn/limelight.vim",
  },
  {
    "windwp/nvim-ts-autotag",
    ft = {
      "javascript",
      "javascriptreact",
      "typescript",
      "typescriptreact",
      "html",
    },
    config = function ()
      require("nvim-ts-autotag").setup()
    end
  },
  {
    'brianhuster/live-preview.nvim',
    dependencies = {
        -- You can choose one of the following pickers
        'ibhagwan/fzf-lua',
    },
    lazy = true,
  },
  {
      "nvim-tree/nvim-tree.lua",
      opts = {
        filters = {
          git_ignored = false,
        }
      }
  },
  {
      "mason-org/mason.nvim",
      opts = {ensure_installed = {
        "clangd"
      }
    ,}
  },
  {
  	"nvim-treesitter/nvim-treesitter",
  	opts = {
  		ensure_installed = {
  			"vim", "lua", "vimdoc",
       "html", "css","javascript",
        "typescript","tsx","go"
  		},
  	},
  },
  {
      "kylechui/nvim-surround",
      version = "^4.0.0", -- Use for stability; omit to use `main` branch for the latest features
      event = "VeryLazy",
      config = function()
          require("nvim-surround").setup()
      end
  },

  -- Default cmp/cmp-buffer word patterns are ASCII-only (\h, \w), so words
  -- with ä/ö/ü/ß get split ("würde" -> "w", "rde"). \k uses 'iskeyword',
  -- whose default 192-255 range covers the German umlauts and ß.
  {
    "hrsh7th/nvim-cmp",
    opts = function(_, opts)
      opts.completion = opts.completion or {}
      opts.completion.keyword_pattern = [[\k\+]]
      for _, source in ipairs(opts.sources or {}) do
        if source.name == "buffer" then
          source.option = vim.tbl_extend("force", source.option or {}, {
            keyword_pattern = [[\k\+]],
          })
        end
      end
      return opts
    end,
  },

  -- Telescope is replaced by fzf-lua. Disabling here overrides NvChad's own
  -- spec; lazy silently prunes it from any `dependencies` list that names it.
  -- Note: `:Lazy clean` will then offer to delete nvim-data/lazy/telescope.nvim.
  -- Use `cond = false` instead if you'd rather keep the directory on disk.
  { "nvim-telescope/telescope.nvim", enabled = false },

  {
    "ibhagwan/fzf-lua",
    -- lua/configs/lazy.lua sets defaults.lazy = true, so a load trigger is
    -- required; the cmd stub forwards args verbatim on first use.
    cmd = "FzfLua",
    opts = function()
      return require "configs.fzflua"
    end,
  },
}

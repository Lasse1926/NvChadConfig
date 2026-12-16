-- nvim-lspconfig: default configs for each server (lsp/*.lua on the runtimepath).
-- Mason: installs server and tool binaries and puts them on PATH.
-- lazydev: teaches lua_ls about the Neovim API and your plugins.

-- Mason package names (not lspconfig names). clangd/ols/ncat/rust come from
-- elsewhere too, but clangd is pinned here so every machine gets one.
local ensure_installed = {
  "lua-language-server",
  "clangd",
  "pyright",
  "typescript-language-server",
  "eslint-lsp",
  "html-lsp",
  "css-lsp",
  -- formatters (C/C++ are formatted by clangd itself)
  "stylua",
  -- debug adapter for C/C++ (lua/custom/dap.lua)
  "codelldb",
}

return {
  {
    "neovim/nvim-lspconfig",
    lazy = false, -- only adds lsp/*.lua configs; must be on rtp before files open
    config = function()
      require "config.lsp"
    end,
  },
  {
    "mason-org/mason.nvim",
    lazy = false, -- puts Mason's bin folder on PATH at startup
    opts = {},
    config = function(_, opts)
      require("mason").setup(opts)

      -- Install anything missing from the list above (in the background).
      local registry = require "mason-registry"
      registry.refresh(function()
        for _, name in ipairs(ensure_installed) do
          local ok, pkg = pcall(registry.get_package, name)
          if ok and not pkg:is_installed() and not pkg:is_installing() then
            pkg:install()
          end
        end
      end)
    end,
  },
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
        { path = "snacks.nvim", words = { "Snacks" } },
      },
    },
  },
  -- lazydev completions in blink (merged into completion.lua's sources)
  {
    "saghen/blink.cmp",
    opts = {
      sources = {
        default = { "lazydev" },
        providers = {
          lazydev = { name = "LazyDev", module = "lazydev.integrations.blink", score_offset = 100 },
        },
      },
    },
  },
}

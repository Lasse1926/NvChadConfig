-- Completion: blink.cmp, with LuaSnip as the snippet engine.
-- Keys follow the old NvChad/nvim-cmp setup:
--   <C-n>/<C-p> or <Tab>/<S-Tab>  next/prev item (Tab also jumps in snippets)
--   <CR> accept   <C-y>/<C-Space> open/docs   <C-e> close   <C-d>/<C-f> scroll docs
return {
  "saghen/blink.cmp",
  version = "1.*", -- release tag => prebuilt fuzzy matcher is downloaded
  event = { "InsertEnter", "CmdlineEnter" },
  dependencies = {
    {
      "L3MON4D3/LuaSnip",
      version = "v2.*",
      dependencies = "rafamadriz/friendly-snippets",
      config = function()
        local ls = require "luasnip"
        ls.config.set_config { history = true, updateevents = "TextChanged,TextChangedI" }
        require("luasnip.loaders.from_vscode").lazy_load() -- friendly-snippets
        require("luasnip.loaders.from_lua").lazy_load {
          paths = { vim.fn.stdpath "config" .. "/lua/lua_snippets" },
        }

        -- Leaving insert mode ends the snippet, so <Tab> doesn't jump back
        -- into an old one later (LuaSnip #258).
        vim.api.nvim_create_autocmd("InsertLeave", {
          callback = function()
            if ls.session.current_nodes[vim.api.nvim_get_current_buf()] and not ls.session.jump_active then
              ls.unlink_current()
            end
          end,
        })
      end,
    },
  },
  ---@module "blink.cmp"
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      preset = "none",
      ["<C-n>"] = { "select_next", "fallback" },
      ["<C-p>"] = { "select_prev", "fallback" },
      ["<Tab>"] = { "select_next", "snippet_forward", "fallback" },
      ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      ["<CR>"] = { "accept", "fallback" },
      ["<C-Space>"] = { "show", "show_documentation", "hide_documentation" },
      -- Same as <C-Space>: Alacritty on Windows doesn't pass Ctrl+Space through.
      ["<C-y>"] = { "show", "show_documentation", "hide_documentation" },
      ["<C-e>"] = { "hide", "fallback" },
      ["<C-d>"] = { "scroll_documentation_up", "fallback" },
      ["<C-f>"] = { "scroll_documentation_down", "fallback" },
    },
    snippets = { preset = "luasnip" },
    completion = {
      -- Nothing is selected until you press <Tab>/<C-n>, so <CR> on an
      -- untouched menu just makes a new line.
      list = { selection = { preselect = false, auto_insert = true } },
      documentation = { auto_show = true, auto_show_delay_ms = 200 },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
      per_filetype = {
        org = { inherit_defaults = true, "orgmode" },
      },
      providers = {
        orgmode = {
          name = "Orgmode",
          module = "orgmode.org.autocompletion.blink",
          fallbacks = { "buffer" },
        },
      },
    },
    fuzzy = {
      implementation = "prefer_rust_with_warning",
      max_typos = 0, -- default allows 1 typo per 4 letters; too loose
    },
  },
  opts_extend = { "sources.default" },
}

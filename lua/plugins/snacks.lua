-- snacks.nvim: a set of small modules; each one is off unless enabled here.
-- Off on purpose: dashboard, scroll, animate, image, picker (fzf-lua is used),
-- lazygit (neogit is used).

-- Three separate terminals: the env value only makes their ids differ, so
-- each key toggles its own terminal instead of sharing one.
local function term(position)
  return function()
    Snacks.terminal.toggle(nil, {
      env = { NVIM_TERM_SLOT = position },
      win = { position = position },
    })
  end
end

-- Snacks.explorer() only opens; close it if it is already open.
local function toggle_explorer()
  local open = Snacks.picker.get { source = "explorer" }[1]
  if open then
    open:close()
  else
    Snacks.explorer()
  end
end

return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  ---@type snacks.Config
  opts = {
    -- QoL
    bigfile = { enabled = true },
    quickfile = { enabled = true },
    words = { enabled = true },
    scratch = { enabled = true },

    -- UI
    indent = { enabled = true, animate = { enabled = false } },
    scope = { enabled = true },
    input = { enabled = true },
    notifier = { enabled = true },
    statuscolumn = { enabled = true },

    -- Tools
    terminal = { enabled = true },
    explorer = { enabled = true, replace_netrw = false }, -- oil handles directories
    zen = { enabled = true },
    dim = { enabled = true, animate = { enabled = false } },

    picker = {
      sources = {
        -- Show hidden and gitignored files in the sidebar (old nvim-tree had
        -- git_ignored = false).
        explorer = {
          hidden = true,
          ignored = true,
          -- <C-n> closes the sidebar from inside it too (picker default: next item)
          win = {
            list = { keys = { ["<c-n>"] = "close" } },
            input = { keys = { ["<c-n>"] = { "close", mode = { "n", "i" } } } },
          },
        },
      },
    },
  },
  keys = {
    -- Terminals (<C-x> leaves terminal mode, see config/keymaps.lua)
    { "<A-i>", term "float", mode = { "n", "t" }, desc = "Terminal | Toggle floating" },
    { "<A-h>", term "bottom", mode = { "n", "t" }, desc = "Terminal | Toggle horizontal" },
    { "<A-v>", term "right", mode = { "n", "t" }, desc = "Terminal | Toggle vertical" },
    { "<leader>pt", function() require("custom.term_picker").pick() end, desc = "Find | Hidden terminals" },

    -- Explorer sidebar
    { "<C-n>", toggle_explorer, desc = "Explorer | Toggle sidebar" },
    { "<leader>e", function() Snacks.explorer.reveal() end, desc = "Explorer | Reveal current file" },

    -- Focus
    { "<leader>z", function() Snacks.zen() end, desc = "Zen | Toggle zen mode" },

    -- Misc
    { "<leader>.", function() Snacks.scratch() end, desc = "Scratch | Toggle scratch buffer" },
    { "<leader>S", function() Snacks.scratch.select() end, desc = "Scratch | Select scratch buffer" },
    { "<leader>gB", function() Snacks.gitbrowse() end, mode = { "n", "x" }, desc = "Git | Open in browser" },
    { "<leader>x", function() Snacks.bufdelete() end, desc = "Buffer | Close (keep window)" },
    { "<leader>N", function() Snacks.notifier.show_history() end, desc = "Notify | History" },
    { "]]", function() Snacks.words.jump(vim.v.count1) end, desc = "Words | Next reference" },
    { "[[", function() Snacks.words.jump(-vim.v.count1) end, desc = "Words | Previous reference" },
  },
  init = function()
    vim.api.nvim_create_autocmd("User", {
      pattern = "VeryLazy",
      callback = function()
        Snacks.toggle.option("number", { name = "Line numbers" }):map "<leader>n"
        Snacks.toggle.option("relativenumber", { name = "Relative numbers" }):map "<leader>rn"
      end,
    })
  end,
}

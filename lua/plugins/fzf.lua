-- Built-in colorschemes (blue, desert, ...) are hidden from <leader>th so the
-- picker only lists the themes in lua/themes/.
local function builtin_colorschemes()
  local patterns = {}
  for _, path in ipairs(vim.fn.globpath(vim.env.VIMRUNTIME, "colors/*", false, true)) do
    local name = vim.fn.fnamemodify(path, ":t:r")
    table.insert(patterns, "^" .. vim.pesc(name) .. "$")
  end
  return patterns
end

return {
  "ibhagwan/fzf-lua",
  cmd = "FzfLua",
  keys = {
    { "<leader>ff", "<cmd>FzfLua files<CR>", desc = "Find | Files" },
    { "<leader>fa", "<cmd>FzfLua files follow=true no_ignore=true hidden=true<CR>", desc = "Find | All files" },
    { "<leader>fw", "<cmd>FzfLua live_grep<CR>", desc = "Find | Live grep" },
    { "<leader>fb", "<cmd>FzfLua buffers<CR>", desc = "Find | Buffers" },
    { "<leader>fh", "<cmd>FzfLua helptags<CR>", desc = "Find | Help tags" },
    { "<leader>fo", "<cmd>FzfLua oldfiles<CR>", desc = "Find | Old files" },
    { "<leader>fz", "<cmd>FzfLua blines<CR>", desc = "Find | Lines in buffer" },
    { "<leader>ma", "<cmd>FzfLua marks<CR>", desc = "Find | Marks" },
    { "<leader>cm", "<cmd>FzfLua git_commits<CR>", desc = "Git | Commits" },
    { "<leader>gt", "<cmd>FzfLua git_status<CR>", desc = "Git | Status" },
    { "<leader>th", "<cmd>FzfLua colorschemes<CR>", desc = "Theme | Pick colorscheme" },

    -- LSP pickers. Lowercase = current buffer, uppercase = whole project.
    { "<leader>fs", "<cmd>FzfLua lsp_document_symbols<CR>", desc = "Lsp | Symbols in file" },
    { "<leader>fS", "<cmd>FzfLua lsp_live_workspace_symbols<CR>", desc = "Lsp | Symbols in project" },
    { "<leader>fr", "<cmd>FzfLua lsp_references<CR>", desc = "Lsp | References" },
    { "<leader>fR", "<cmd>FzfLua lsp_finder<CR>", desc = "Lsp | Finder (refs/defs/impls)" },
    { "<leader>fe", "<cmd>FzfLua lsp_document_diagnostics<CR>", desc = "Lsp | Diagnostics in file" },
    { "<leader>fE", "<cmd>FzfLua lsp_workspace_diagnostics<CR>", desc = "Lsp | Diagnostics in project" },
    -- Parser-based, works without a language server.
    { "<leader>ft", "<cmd>FzfLua treesitter<CR>", desc = "Find | Treesitter symbols" },

    -- Searchable list of all keymaps (lua/custom/cheatsheet.lua)
    { "<leader>ch", function() require("custom.cheatsheet").open() end, desc = "Keys | Cheatsheet" },

    -- Diff the current file against a picked file (lua/custom/filediff.lua)
    { "<leader>fd", "<cmd>DiffPick<CR>", desc = "File | Diff against picked file" },
  },
  init = function()
    vim.api.nvim_create_user_command("DiffPick", function()
      require("custom.filediff").pick_and_diff()
    end, { desc = "File | Diff against picked file" })

    -- Use fzf-lua for vim.ui.select (code actions, pickers in plugins, ...).
    -- Registered on first use so fzf-lua still loads lazily.
    ---@diagnostic disable-next-line: duplicate-set-field
    vim.ui.select = function(...)
      require("fzf-lua").register_ui_select()
      return vim.ui.select(...)
    end
  end,
  opts = function()
    return {
      "telescope", -- telescope-like layout, keymaps and actions
      fzf_opts = { ["--layout"] = "reverse" }, -- prompt on top
      fzf_colors = true, -- derive picker colors from the active colorscheme
      winopts = {
        width = 0.87,
        height = 0.80,
        preview = {
          layout = "flex",
          flip_columns = 120,
          horizontal = "right:55%",
          vertical = "up:45%",
        },
      },
      files = { cwd_prompt = false },
      colorschemes = { ignore_patterns = builtin_colorschemes() },
    }
  end,
}

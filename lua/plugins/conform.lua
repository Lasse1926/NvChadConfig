-- Formatting. <leader>fm formats the file (or selection); falls back to the
-- language server's formatter when no formatter is listed for the filetype.
return {
  "stevearc/conform.nvim",
  cmd = "ConformInfo",
  keys = {
    {
      "<leader>fm",
      function() require("conform").format { lsp_format = "fallback" } end,
      mode = { "n", "x" },
      desc = "Format | File or selection",
    },
  },
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      -- C/C++: no entry, so clangd formats them (uses your .clang-format)
    },
    -- Uncomment to format on save:
    -- format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
  },
}

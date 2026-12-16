-- LSP core: diagnostics look, keymaps, and which servers run.
-- Per-server settings live in lsp/<server>.lua (merged over nvim-lspconfig's
-- defaults). Binaries come from Mason (lua/plugins/lsp.lua) or your PATH.
-- Rust is handled by rustaceanvim, Java by nvim-java.

local sev = vim.diagnostic.severity
vim.diagnostic.config {
  virtual_text = { prefix = "" },
  signs = { text = { [sev.ERROR] = "󰅙", [sev.WARN] = "", [sev.INFO] = "󰋼", [sev.HINT] = "󰌵" } },
  underline = true,
  severity_sort = true,
  float = { border = "single" },
}

-- Built-in (Neovim 0.11+): K hover, grn rename, gra code action, grr references,
-- gri implementation, gO document symbols, [d / ]d diagnostics, <C-s> (insert) signature.
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspKeys", { clear = true }),
  callback = function(args)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, desc = "Lsp | " .. desc })
    end
    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "<leader>D", vim.lsp.buf.type_definition, "Go to type definition")
    map("n", "<leader>ra", vim.lsp.buf.rename, "Rename")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>wa", vim.lsp.buf.add_workspace_folder, "Add workspace folder")
    map("n", "<leader>wr", vim.lsp.buf.remove_workspace_folder, "Remove workspace folder")
    map("n", "<leader>wl", function()
      print(vim.inspect(vim.lsp.buf.list_workspace_folders()))
    end, "List workspace folders")
  end,
})

vim.lsp.enable {
  "lua_ls",
  "clangd",
  "pyright",
  "ts_ls",
  "eslint",
  "html",
  "cssls",
  "ols",
  "gdscript",
}

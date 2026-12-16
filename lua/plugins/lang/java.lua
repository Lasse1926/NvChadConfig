-- Java: nvim-java sets up jdtls (and downloads what it needs on first use).
return {
  "nvim-java/nvim-java",
  ft = "java",
  config = function()
    require("java").setup()
    vim.lsp.enable "jdtls"
  end,
}

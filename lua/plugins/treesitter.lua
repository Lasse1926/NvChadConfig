-- nvim-treesitter (main branch): installs parsers + queries only.
-- Highlighting/indent are turned on below per buffer via Neovim's own API.
-- Needs: tree-sitter CLI (scoop install tree-sitter), a C compiler (gcc), tar, curl.
-- The org parser is installed by orgmode itself.
local parsers = {
  "c", "cpp", "css", "dart", "gdscript", "gdshader", "godot_resource", "go",
  "html", "java", "javascript", "lua", "luadoc", "markdown", "markdown_inline",
  "odin", "printf", "python", "rust", "sql", "tsx", "typescript", "typst",
  "vim", "vimdoc", "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false, -- does not support lazy-loading
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").install(parsers) -- no-op when already installed

    -- vimwiki files are markdown
    vim.treesitter.language.register("markdown", "vimwiki")

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("TreesitterStart", { clear = true }),
      callback = function(args)
        -- Fails quietly when no parser exists for this filetype.
        if pcall(vim.treesitter.start, args.buf) then
          vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end,
    })
  end,
}

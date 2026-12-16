**My Neovim config** (standalone, lazy.nvim; formerly based on NvChad)

# Install

Requires Neovim 0.12+ (built for 0.13).

1. Delete or move the old `nvim` config folder.
2. Clone this repo as the config folder:

   ```
   git clone https://github.com/Lasse1926/NvChadConfig.git nvim
   ```

3. Start `nvim`. lazy.nvim installs the plugins; Mason installs the language
   servers in the background (see `lua/plugins/lsp.lua`).

External tools:

- `tree-sitter` CLI and a C compiler (gcc) for treesitter parsers
  (`scoop install tree-sitter`)
- `fzf` and `rg` for fzf-lua
- rustup (rust-analyzer), `ncat` (Godot), ols (Odin) for those languages

# Layout

| Path | Contents |
|---|---|
| `init.lua` | leader, then loads `lua/config/*` and lazy |
| `lua/config/` | options, keymaps, autocmds, lazy setup, LSP core, colorscheme memory |
| `lua/plugins/` | one file per plugin or topic (spec, config and keys together) |
| `lua/plugins/lang/` | language-specific plugins (rust, java, markdown) |
| `lua/themes/` | colorschemes, one file each; pick with `<leader>th` |
| `lua/custom/` | own modules (org extensions, pyrepl, vimwiki, filediff, ...) |
| `lsp/` | per-server LSP overrides, merged over nvim-lspconfig's defaults |
| `after/ftplugin/` | filetype-specific settings |

# Machine-specific settings

`lua/custom/local.lua` and `lua/plugins/dev.lua` are gitignored.

Private wiki paths go in `lua/custom/local.lua`:

```lua
vim.g.vimwiki_list = {
  {
    path = vim.fn.expand("~/vimwiki/"),
    syntax = "markdown",
    ext = ".md",
  },
  {
    path = vim.fn.expand("Path/to/Wiki"),
    syntax = "markdown",
    ext = ".md",
    name = "NewWiki",
  },
}
```

# Credits

1) NvChad, the base this config grew out of: https://github.com/NvChad/NvChad
2) LazyVim starter: https://github.com/LazyVim/starter

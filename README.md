**This repo is my custom Nvim Config**

# Use

use git clone to clone this repo into the same config folder as the nvim folder.

delete old nvim folder

then use this command to clone the repo into a folder named nvim:

git clone https://github.com/Lasse1926/NvChadConfig.git nvim

Then start nvim, the LSPs are installed automatically

## VimWiki

add private wiki paths inside lua/custom/local.lua
```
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

1) LazyVim starter https://github.com/LazyVim/starter as NvChad's starter was inspired by LazyVim's. It made a lot of things easier!
2) NvChad as a base for my Nvim config https://github.com/NvChad/NvChad

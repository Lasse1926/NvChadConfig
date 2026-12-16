local o = vim.o
local opt = vim.opt

-- UI
o.laststatus = 3 -- one global statusline
o.showmode = false -- mode is shown in the statusline
o.splitkeep = "screen"
o.cursorline = true
o.cursorlineopt = "number"
o.number = true
o.relativenumber = true
o.numberwidth = 2
o.ruler = false
o.signcolumn = "yes"
o.wrap = false
opt.fillchars = { eob = " " } -- no ~ after end of buffer
opt.shortmess:append "sI" -- no intro screen
o.title = true
o.titlestring = "nvim - %{fnamemodify(getcwd(), ':~')}"

-- Editing
o.clipboard = "unnamedplus"
o.mouse = "" -- mouse off
o.undofile = true
opt.whichwrap:append "<>[]hl" -- h/l wrap to previous/next line

-- Indenting
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.softtabstop = 2
o.smartindent = true

-- Search
o.ignorecase = true
o.smartcase = true
o.grepprg = "rg --vimgrep --smart-case"

-- Windows
o.splitbelow = true
o.splitright = true

-- Timing
o.timeoutlen = 400 -- time to finish a mapping like <leader>xx
o.updatetime = 250

-- Unused remote-plugin providers
vim.g.loaded_node_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

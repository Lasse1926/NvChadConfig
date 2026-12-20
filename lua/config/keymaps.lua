-- Plugin-independent keymaps. Plugin keymaps live in the plugin's own
-- spec (`keys = {...}`) under lua/plugins/.
local map = vim.keymap.set

-- General
map("n", ";", ":", { desc = "Cmd | Enter command mode" })
-- <Esc> also clears multicursors (Neovim's own clear key, CTRL-L, is used for
-- window movement below). `gQ` brings the last cursors back.
local mc_ns = vim.api.nvim_create_namespace "nvim.multicursor"
local function has_multicursors()
  return #vim.api.nvim_buf_get_extmarks(0, mc_ns, 0, -1, { limit = 1 }) > 0
end
local function clear_multicursors()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end

map("n", "<Esc>", function()
  vim.cmd.nohlsearch()
  clear_multicursors()
end, { desc = "General | Clear search highlight and multicursors" })

-- Visual: first <Esc> removes the cursors and keeps the selection,
-- the next <Esc> leaves Visual mode as usual.
map("x", "<Esc>", function()
  if has_multicursors() then
    clear_multicursors()
  else
    vim.api.nvim_feedkeys(vim.keycode "<Esc>", "n", false)
  end
end, { desc = "General | Clear multicursors, else leave Visual" })
map("n", "<C-c>", "<Nop>", { desc = "Disable Ctrl-C" })

-- Comment (built-in gc)
map("n", "<leader>/", "gcc", { desc = "Toggle comment", remap = true })
map("x", "<leader>/", "gc", { desc = "Toggle comment", remap = true })

-- Windows
map("n", "<C-h>", "<C-w>h", { desc = "Window | Left" })
map("n", "<C-l>", "<C-w>l", { desc = "Window | Right" })
map("n", "<C-j>", "<C-w>j", { desc = "Window | Down" })
map("n", "<C-k>", "<C-w>k", { desc = "Window | Up" })

-- Insert-mode movement
map("i", "<C-b>", "<Esc>^i", { desc = "Insert | Beginning of line" })
map("i", "<C-e>", "<End>", { desc = "Insert | End of line" })
map("i", "<C-h>", "<Left>", { desc = "Insert | Left" })
map("i", "<C-l>", "<Right>", { desc = "Insert | Right" })
map("i", "<C-j>", "<Down>", { desc = "Insert | Down" })
map("i", "<C-k>", "<Up>", { desc = "Insert | Up" })

-- Terminal
map("t", "<C-x>", "<C-\\><C-N>", { desc = "Terminal | Normal mode" })

-- File paths
map("n", "<leader>yr", function()
  local path = vim.fn.expand "%:."
  vim.fn.setreg("+", path)
  print("Copied: " .. path)
end, { desc = "File | Copy relative path" })

map("n", "<leader>yp", function()
  local path = vim.fn.expand "%:p"
  vim.fn.setreg("+", path)
  print("Copied: " .. path)
end, { desc = "File | Copy absolute path" })

-- Spelling
map("n", "<leader>le", function()
  vim.opt_local.spell = not vim.opt_local.spell:get()
  vim.opt_local.spelllang = "en_us"
end, { desc = "Spell | Toggle English" })

map("n", "<leader>lg", function()
  vim.opt_local.spell = not vim.opt_local.spell:get()
  vim.opt_local.spelllang = "de_20"
end, { desc = "Spell | Toggle German" })

map("x", "<leader>lg", function()
  vim.cmd 'normal! "zy'
  vim.cmd("grep! " .. vim.fn.escape(vim.fn.getreg "z", [[\ /]]))
end, { desc = "Spell | Grep selected text" })

-- Open in the system: in oil the entry under the cursor (default app),
-- elsewhere the current file's folder in Windows Explorer.
map("n", "<leader>ie", function()
  if vim.bo.filetype == "oil" then
    local oil = require "oil"
    local entry, dir = oil.get_cursor_entry(), oil.get_current_dir()
    if entry and dir then
      vim.ui.open(dir .. entry.name)
    end
    return
  end
  local path = vim.fn.expand "%:p"
  if vim.fn.isdirectory(path) == 0 then
    path = vim.fn.fnamemodify(path, ":h")
  end
  vim.fn.jobstart({ "explorer", path }, { detach = true })
end, { desc = "File | Open in Explorer" })

-- Python REPL in a floating terminal (lua/custom/pyrepl.lua)
vim.api.nvim_create_user_command("PyRepl", function()
  require("custom.pyrepl").toggle()
end, { desc = "Python | Toggle REPL" })
map({ "n", "t" }, "<A-p>", "<cmd>PyRepl<CR>", { desc = "Python | Toggle REPL" })
map("n", "<A-P>", function()
  require("custom.pyrepl").paste_last_output()
end, { desc = "Python | Paste last REPL output" })

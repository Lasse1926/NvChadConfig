-- Remembers the last colorscheme across restarts.
-- Pick one with <leader>th (fzf-lua, live preview); the choice is saved
-- automatically through the ColorScheme event.
local M = {}

local default = "eldritch"
local file = vim.fn.stdpath "state" .. "/colorscheme"

local function read_saved()
  local f = io.open(file, "r")
  if not f then
    return nil
  end
  local name = f:read "*l"
  f:close()
  return name
end

local function save(name)
  local f = io.open(file, "w")
  if f then
    f:write(name)
    f:close()
  end
end

function M.setup()
  local name = read_saved() or default
  if not pcall(vim.cmd.colorscheme, name) then
    pcall(vim.cmd.colorscheme, default)
  end

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("SaveColorscheme", { clear = true }),
    callback = function(args)
      save(args.match)
    end,
  })
end

return M

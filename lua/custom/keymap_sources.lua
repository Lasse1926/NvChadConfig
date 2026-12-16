-- Records where every vim.keymap.set() call comes from (file + line), so the
-- cheatsheet can show it. Neovim itself only remembers this for Vimscript
-- mappings unless started with -V1. Loaded first thing in init.lua.
local M = {}

---@type table<string, {file: string, line: integer}>
M.sources = {}

local function raw_lhs(lhs)
  local leader = vim.g.mapleader or "\\"
  local localleader = vim.g.maplocalleader or "\\"
  lhs = lhs:gsub("<[Ll][Ee][Aa][Dd][Ee][Rr]>", function() return leader end)
  lhs = lhs:gsub("<[Ll][Oo][Cc][Aa][Ll][Ll][Ee][Aa][Dd][Ee][Rr]>", function() return localleader end)
  return vim.keycode(lhs)
end

--- Readable, comparable form of raw key bytes. keytrans() unifies the
--- different byte forms of one key (<C-h> vs ^H); ^J needs extra help.
function M.norm(raw)
  return (vim.fn.keytrans(raw):gsub("<NL>", "<C-J>"))
end

--- Key used by both the recorder and the cheatsheet lookup.
function M.key(mode, raw, buf)
  return mode .. "\0" .. M.norm(raw) .. "\0" .. (buf or 0)
end

function M.install()
  local set = vim.keymap.set
  ---@diagnostic disable-next-line: duplicate-set-field
  vim.keymap.set = function(mode, lhs, rhs, opts)
    local info = debug.getinfo(2, "Sl")
    if info and info.source:sub(1, 1) == "@" and type(lhs) == "string" then
      local buf = opts and opts.buffer
      if buf == true then
        buf = vim.api.nvim_get_current_buf()
      elseif buf == 0 then
        buf = vim.api.nvim_get_current_buf()
      end
      local raw = raw_lhs(lhs)
      for _, m in ipairs(type(mode) == "table" and mode or { mode }) do
        M.sources[M.key(m == "" and " " or m, raw, buf or nil)] = { file = info.source:sub(2), line = info.currentline }
      end
    end
    return set(mode, lhs, rhs, opts)
  end
end

return M

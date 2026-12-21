-- Insert TODO headings that carry an inactive date line, like capture's "%u".
-- Mapped in lua/custom/org/orgmode.lua: <leader>oit, <leader>oiT, <leader>oic (child).

local M = {}

-- Below the heading under the cursor, add "[YYYY-MM-DD Day]" (same call capture uses for %u).
local function add_date_line()
  local lnum = vim.fn.line "."
  local stars = vim.fn.getline(lnum):match "^(%*+)%s"
  if not stars then
    return
  end
  local Date = require "orgmode.objects.date"
  local indent = require("orgmode.config"):should_indent(0) and string.rep(" ", #stars + 1) or ""
  vim.fn.append(lnum, indent .. Date.today():to_wrapped_string(false))
end

-- Same level, after the current heading's subtree (orgmode's <leader>oit).
function M.todo()
  require("orgmode").action "org_mappings.insert_todo_heading_respect_content"
  add_date_line()
end

-- Same level, right below the current heading (orgmode's <leader>oiT).
function M.todo_here()
  require("orgmode").action "org_mappings.insert_todo_heading"
  add_date_line()
end

-- One level deeper, as the last child of the current heading.
function M.child()
  local has_parent = vim.fn.getline("."):match "^%*+%s" or vim.fn.search("^\\*\\+\\s", "bnW") > 0
  require("orgmode").action "org_mappings.insert_todo_heading_respect_content"
  if has_parent then
    local lnum = vim.fn.line "."
    vim.fn.setline(lnum, "*" .. vim.fn.getline(lnum))
  end
  add_date_line()
end

return M

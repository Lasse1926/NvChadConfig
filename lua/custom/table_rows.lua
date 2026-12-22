-- Markdown tables with multi-line cells: a |===|===| row in the table body is
-- drawn as a separator, and everything between two separators is one row.
local M = {}

local function is_separator(text)
  return text:match "^%s*|[%s|=]*=[%s|=]*|%s*$" ~= nil
end

-- Draw separator rows as borders. Overrides render-markdown internals.
function M.setup_render()
  local Parser = require "render-markdown.parser.table"
  local Render = require "render-markdown.render.markdown.table"

  -- Keep the dashes from widening the columns.
  local parse_row = Parser.row
  function Parser:row(node, ...)
    local row = parse_row(self, node, ...)
    if row and node.type == "pipe_table_row" and is_separator(node.text) then
      row.separator = true
      local pad = self.config.padding
      for _, cell in ipairs(row.cells) do
        cell.width, cell.space, cell.units = 0, { left = pad, right = pad }, {}
      end
    end
    return row
  end

  local row_fits = Render.row_fits
  function Render:row_fits(row)
    return row.separator or row_fits(self, row)
  end

  -- Reuse the header delimiter drawing, with this row as the delimiter.
  local draw_row = Render.row
  function Render:row(row)
    if not row.separator then
      return draw_row(self, row)
    end
    local delim = self.data.delim
    self.data.delim = row.node
    self:delimiter()
    self.data.delim = delim
  end
end

local function cells_of(row, buf)
  local cells = {}
  for cell in row:iter_children() do
    if cell:type() == "pipe_table_cell" then
      cells[#cells + 1] = vim.trim(vim.treesitter.get_node_text(cell, buf))
    end
  end
  return cells
end

-- Join the lines of one row; blank lines are kept so columns stay lined up.
local function merge(group)
  local out = {}
  for col = 1, #group[1] do
    local parts = {}
    for _, cells in ipairs(group) do
      parts[#parts + 1] = cells[col] or ""
    end
    while parts[#parts] == "" do
      parts[#parts] = nil
    end
    out[col] = table.concat(parts, "<br>")
  end
  return "| " .. table.concat(out, " | ") .. " |"
end

-- Rewrite the table under the cursor to one line per row, joined with <br>.
function M.to_br()
  local buf = vim.api.nvim_get_current_buf()
  local lnum = vim.fn.line "."
  vim.treesitter.get_parser(buf, "markdown"):parse(true)
  local node = vim.treesitter.get_node { pos = { lnum - 1, vim.fn.indent(lnum) }, lang = "markdown", ignore_injections = true }
  while node and node:type() ~= "pipe_table" do
    node = node:parent()
  end
  if not node then
    return vim.notify("No table under the cursor", vim.log.levels.WARN)
  end

  local first, last, groups, separators = nil, nil, { {} }, 0
  for row in node:iter_children() do
    if row:type() == "pipe_table_row" then
      local r = row:start()
      first, last = first or r, r
      if is_separator(vim.treesitter.get_node_text(row, buf)) then
        separators = separators + 1
        groups[#groups + 1] = {}
      else
        table.insert(groups[#groups], cells_of(row, buf))
      end
    end
  end
  -- Without separators every line is already its own row.
  if separators == 0 then
    return vim.notify("Table has no |===| separators, nothing to merge", vim.log.levels.INFO)
  end

  local indent = vim.fn.getline(first + 1):match "^%s*"
  local lines = {}
  for _, group in ipairs(groups) do
    if #group > 0 then
      lines[#lines + 1] = indent .. merge(group)
    end
  end
  vim.api.nvim_buf_set_lines(buf, first, last + 1, false, lines)
  vim.api.nvim_win_set_cursor(0, { first + 1, 0 })
  require("lazy").load { plugins = { "vim-table-mode" } }
  vim.fn["tablemode#table#Realign"] "."
end

return M

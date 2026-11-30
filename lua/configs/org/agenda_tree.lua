-- "Todo tree" agenda view (<leader>oa T): open todos drawn as a tree.
--   - Top-level todos are sorted like the normal todo view (priority, category).
--   - Children stay in file order under their nearest shown TODO ancestor.
--   - Todos that todo_deps would refuse to mark done are greyed out
--     (open child without :NOBLOCKING:, or earlier open sibling under :ORDERED:).
--
-- Patches the private OrgAgendaTodosType:_sort and :_build_line, only for
-- views whose id starts with "T_". If something fails, the view falls back
-- to the normal flat list and a warning is shown.

local M = {}

local VIEW_ID = "^T_"

local function key(headline)
  return headline.file.filename .. ":" .. headline:get_range().start_line
end

local function is_tree_view(view)
  return view.id and view.id:match(VIEW_ID)
end

local warned = false
local function warn(err)
  if warned then
    return
  end
  warned = true
  vim.schedule(function()
    vim.notify("org agenda tree: " .. tostring(err) .. " (showing flat list)", vim.log.levels.WARN)
  end)
end

-- Reorders `todos` in place into tree order; returns { [key] = prefix }.
local function build_tree(view, todos, sort)
  local shown = {}
  for _, h in ipairs(todos) do
    shown[key(h)] = h
  end

  local children, roots = {}, {}
  for _, h in ipairs(todos) do
    local parent_key
    local current = h
    while current:get_level() > 1 do
      current = current:get_parent_headline()
      if not current then
        break
      end
      if shown[key(current)] then
        parent_key = key(current)
        break
      end
    end
    if parent_key then
      children[parent_key] = children[parent_key] or {}
      table.insert(children[parent_key], h)
    else
      table.insert(roots, h)
    end
  end

  sort(view, roots)
  for _, list in pairs(children) do
    table.sort(list, function(a, b)
      return a.index < b.index
    end)
  end

  local ordered, prefixes = {}, {}
  local function walk(h, indent, is_last, is_root)
    local k = key(h)
    -- No trailing space: add_token puts one separator space before the TODO keyword.
    prefixes[k] = is_root and "" or (indent .. (is_last and "└─" or "├─"))
    table.insert(ordered, h)
    local kids = children[k] or {}
    local child_indent = is_root and "" or (indent .. (is_last and "   " or "│  "))
    for i, kid in ipairs(kids) do
      walk(kid, child_indent, i == #kids, false)
    end
  end
  for _, root in ipairs(roots) do
    walk(root, "", true, true)
  end

  for i = 1, #todos do
    todos[i] = ordered[i]
  end
  return prefixes
end

-- Rebuilds the line's tokens: category, tree prefix, then the rest.
-- Token columns are fixed when added, so tokens can't be inserted in place.
local function decorate(line, prefix, blocked)
  local Token = require "orgmode.agenda.view.token"
  local tokens = line.tokens
  line.tokens = {}
  line.col_counter = 1
  for i, t in ipairs(tokens) do
    if i > 1 and blocked and not t.virt_text_pos then
      t.hl_group = "Comment"
    end
    line:add_token(t)
    if i == 1 and prefix ~= "" then
      line:add_token(Token:new { content = prefix, hl_group = blocked and "Comment" or "NonText" })
    end
  end
end

function M.setup()
  local ok, TodosType = pcall(require, "orgmode.agenda.types.todo")
  if not ok or type(TodosType._sort) ~= "function" or type(TodosType._build_line) ~= "function" then
    warn "orgmode internals changed, tree view is off"
    return
  end
  local deps = require "configs.org.todo_deps"

  local sort = TodosType._sort
  function TodosType:_sort(todos)
    if not is_tree_view(self) then
      return sort(self, todos)
    end
    local copy = { unpack(todos) }
    local ok_tree, result = pcall(build_tree, self, todos, sort)
    if ok_tree then
      self._tree = result
    else
      self._tree = nil
      for i, h in ipairs(copy) do
        todos[i] = h
      end
      warn(result)
      sort(self, todos)
    end
    return todos
  end

  local build_line = TodosType._build_line
  function TodosType:_build_line(headline, metadata)
    local line = build_line(self, headline, metadata)
    if not (is_tree_view(self) and self._tree) then
      return line
    end
    local ok_line, err = pcall(function()
      local prefix = self._tree[key(headline)] or ""
      local blocked = deps.find_blocker(headline) ~= nil
      decorate(line, prefix, blocked)
    end)
    if not ok_line then
      warn(err)
    end
    return line
  end
end

return M

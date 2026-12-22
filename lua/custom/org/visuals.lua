-- Org heading visuals:
--   * per-level heading colors + full-width tinted bars, built from the
--     active colorscheme (bright text on a faint tint of that color)
--   * folded headings get a slightly stronger tint
--   * folds don't swallow the blank lines right before the next heading
--   * [[url][text]] links render as "<icon> text" (web / file / heading icon)
-- Wired up in: lua/custom/org/orgmode.lua (setup) and after/ftplugin/org.lua (attach)

local M = {}

-- Palette key per heading level (levels 7+ reuse the last one).
local LEVEL_COLORS = { "purple", "cyan", "green", "orange", "baby_pink", "nord_blue" }
-- Each key takes its color from a highlight group of the active colorscheme,
-- so headings follow theme switches (<leader>th).
local SOURCE_GROUPS = {
  purple = { "@keyword", "Keyword", "Statement" },
  cyan = { "@function", "Function" },
  green = { "@string", "String" },
  orange = { "@constant", "Constant", "Number" },
  baby_pink = { "@type", "Type" },
  nord_blue = { "Special", "Identifier" },
}
-- Fallbacks if a group has no color (eldritch values).
local FALLBACK = {
  black = "#171928",
  purple = "#A48CF2",
  cyan = "#04D1F9",
  green = "#37F499",
  orange = "#F7C67F",
  baby_pink = "#F265B5",
  nord_blue = "#7081D0",
}
-- How much of the heading color is mixed into the background (0..1).
local BAR_MIX = 0.15 -- open heading bar
local FOLD_MIX = 0.25 -- folded heading bar
local AGENDA_CURSOR_MIX = 0.20 -- agenda cursor line (level-1 color)

local ns = vim.api.nvim_create_namespace "org_visuals"

local function heading_level(line)
  local stars = line:match "^(%*+)%s" or line:match "^(%*+)$"
  return stars and #stars or nil
end

-- ---------------------------------------------------------------- colors ---

local function group_fg(name)
  local hl = vim.api.nvim_get_hl(0, { name = name, link = false })
  return hl.fg and string.format("#%06x", hl.fg) or nil
end

local function palette()
  return setmetatable({}, {
    __index = function(_, k)
      for _, group in ipairs(SOURCE_GROUPS[k] or {}) do
        local color = group_fg(group)
        if color then
          return color
        end
      end
      return FALLBACK[k]
    end,
  })
end

-- Mix `amount` (0..1) of hex color `a` into hex color `b`.
local function mix(a, b, amount)
  local function rgb(hex)
    hex = hex:gsub("#", "")
    return tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16)
  end
  local r1, g1, b1 = rgb(a)
  local r2, g2, b2 = rgb(b)
  local function c(x, y)
    return math.floor(x * amount + y * (1 - amount) + 0.5)
  end
  return string.format("#%02x%02x%02x", c(r1, r2), c(g1, g2), c(b1, b2))
end

-- Folded-bar bg per level, and cache of combined "<source fg> on folded bar"
-- groups (built lazily in foldtext, since orgmode defines its keyword/tag
-- groups after we run). Both reset whenever highlights are recomputed.
local fold_bgs = {}
local fold_part_groups = {}

local function set_highlights()
  local p = palette()
  local normal_bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  local base = normal_bg and string.format("#%06x", normal_bg) or p.black
  for n = 1, 8 do
    local color = p[LEVEL_COLORS[math.min(n, #LEVEL_COLORS)]]
    fold_bgs[n] = mix(color, base, FOLD_MIX)
    vim.api.nvim_set_hl(0, "@org.headline.level" .. n, { fg = color, bold = true })
    vim.api.nvim_set_hl(0, "OrgHeadingBg" .. n, { bg = mix(color, base, BAR_MIX) })
    vim.api.nvim_set_hl(0, "OrgHeadingFold" .. n, { fg = color, bg = fold_bgs[n], bold = true })
  end
  fold_part_groups = {}

  -- Agenda cursor line: stronger than the theme's CursorLine.
  vim.api.nvim_set_hl(0, "OrgAgendaCursorLine", { bg = mix(p[LEVEL_COLORS[1]], base, AGENDA_CURSOR_MIX) })
end

-- Highlight group with `source`'s foreground on level `level`'s folded bar.
local function fold_part(source, level)
  local name = "OrgFold_" .. source:gsub("[^%w]", "_") .. "_" .. level
  if not fold_part_groups[name] then
    local src = vim.api.nvim_get_hl(0, { name = source, link = false })
    vim.api.nvim_set_hl(0, name, { fg = src.fg, bg = fold_bgs[level], bold = src.bold })
    fold_part_groups[name] = true
  end
  return name
end

-- TODO keywords from the orgmode config: { TODO = "todo", DONE = "done", ... }
local function keyword_types()
  local ok, config = pcall(require, "orgmode.config")
  local list = ok and config.org_todo_keywords or { "TODO", "|", "DONE" }
  local types, kind = {}, "todo"
  for _, kw in ipairs(list) do
    if kw == "|" then
      kind = "done"
    else
      types[(kw:gsub("%(.*%)$", ""))] = kind -- strip fast-access key, e.g. "TODO(t)"
    end
  end
  return types
end

-- ------------------------------------------------------------- link icons ---
-- Shared by render_links (open lines) and foldtext (folded headings).

local LINK_WEB = "󰖟 "
local LINK_FILE = "󰈙 "
local LINK_HEADING = "󰌹 " -- internal links: [[*Heading]], [[#id]], [[id:...]]
local LINK_DOMAINS = {
  { "github%.com", "󰊤 " },
  { "gitlab%.com", "󰮠 " },
  { "google%.com", "󰊭 " },
  { "youtube[^.]*%.com", "󰗃 " },
  { "youtu%.be", "󰗃 " },
  { "wikipedia%.org", "󰖬 " },
  { "reddit%.com", "󰑍 " },
  { "stackoverflow%.com", "󰓌 " },
  { "linkedin%.com", "󰌻 " },
  { "discord%.com", "󰙯 " },
  { "slack%.com", "󰒱 " },
  { "neovim%.io", " " },
}

local function link_icon(url)
  if url:match "^https?:" or url:match "^www%." then
    for _, d in ipairs(LINK_DOMAINS) do
      if url:match(d[1]) then
        return d[2]
      end
    end
    return LINK_WEB
  end
  if url:match "^file:" or url:match "^[~./\\]" or url:match "^%a:[/\\]" then
    return LINK_FILE
  end
  return LINK_HEADING
end

-- ------------------------------------------------------------------ folds ---

function M.foldexpr(lnum)
  local line = vim.fn.getline(lnum)
  local level = heading_level(line)
  if level then
    return ">" .. level
  end
  if line:match "^%s*$" then
    local last = vim.fn.line "$"
    for j = lnum + 1, last do
      local next_line = vim.fn.getline(j)
      if not next_line:match "^%s*$" then
        local next_level = heading_level(next_line)
        return next_level and tostring(next_level - 1) or "="
      end
    end
    return "0"
  end
  return "="
end

-- Close the fold of every heading that has body text but no child headings.
-- Parents stay open, so all headings remain visible.
function M.fold_leaves(buf)
  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    return
  end
  vim.api.nvim_win_call(win, function()
    local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
    for i, line in ipairs(lines) do
      local level = heading_level(line)
      if level then
        local has_body = false
        local j = i + 1
        while j <= #lines and not heading_level(lines[j]) do
          has_body = has_body or not lines[j]:match "^%s*$"
          j = j + 1
        end
        local next_level = lines[j] and heading_level(lines[j])
        -- Already closed: foldclose again would close the parent instead
        -- (attach can run twice for one buffer).
        if has_body and not (next_level and next_level > level) and vim.fn.foldclosed(i) == -1 then
          pcall(vim.cmd, i .. "foldclose")
        end
      end
    end
  end)
end

function M.foldtext()
  local start, finish = vim.v.foldstart, vim.v.foldend
  local line = vim.fn.getline(start)
  local level = math.min(heading_level(line) or 1, 8)
  local hl = "OrgHeadingFold" .. level
  local chunks = {}
  local function add(text, group)
    if text ~= "" then
      table.insert(chunks, { text, group })
    end
  end

  -- "** TODO Title   :tag1:tag2:" -> stars | keyword | title | tags
  local stars, rest = line:match "^(%*+%s*)(.*)$"
  if not stars then
    stars, rest = "", line
  end
  add(stars, hl)
  local kw, after = rest:match "^(%u+)(%s.*)$"
  if not kw then
    kw, after = rest:match "^(%u+)$", ""
  end
  local kind = kw and keyword_types()[kw]
  if kind then
    add(kw, fold_part("@org.keyword." .. kind, level))
    rest = after
  end
  -- Links inside the title: "[[url][text]]" -> "<icon> text", like render_links.
  local function add_title(text)
    local init = 1
    while true do
      local s, e, url, desc = text:find("%[%[([^%]]+)%]%[([^%]]+)%]%]", init)
      local s2, e2, url2 = text:find("%[%[([^%]]+)%]%]", init)
      if s2 and (not s or s2 < s) then
        s, e, url, desc = s2, e2, url2, url2
      end
      if not s then
        break
      end
      add(text:sub(init, s - 1), hl)
      add(link_icon(url) .. desc, fold_part("@org.hyperlink", level))
      init = e + 1
    end
    add(text:sub(init), hl)
  end

  local title, gap, tags = rest:match "^(.-)(%s+)(:[%w_@#%%:]+:)%s*$"
  if tags then
    add_title(title .. gap)
    add(tags, fold_part("@org.tag", level))
  else
    add_title(rest)
  end
  local hidden = finish - start
  add("  … " .. hidden .. (hidden == 1 and " line" or " lines"), hl)

  local used = 0
  for _, c in ipairs(chunks) do
    used = used + vim.fn.strdisplaywidth(c[1])
  end
  local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
  local width = vim.api.nvim_win_get_width(0) - (info and info.textoff or 0)
  add(string.rep(" ", math.max(0, width - used)), hl)
  return chunks
end

-- ------------------------------------------------------------------ links ---
-- orgmode conceals "[[url][" and "]]" itself once conceallevel > 0, so
-- [[https://x.com][text]] shows as "text". We add an icon in front, same
-- icons as render-markdown (lua/custom/render_markdown.lua). The cursor
-- line shows the raw link (concealcursor is empty) and gets no icon.

local link_ns = vim.api.nvim_create_namespace "org_link_icons"

local function render_links(buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  vim.api.nvim_buf_clear_namespace(buf, link_ns, 0, -1)
  local cursor_row = vim.api.nvim_get_current_buf() == buf and (vim.fn.line "." - 1) or -1
  for row, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
    if row - 1 ~= cursor_row and line:find("[[", 1, true) then
      local init = 1
      while true do
        local s, e, url = line:find("%[%[([^%]]+)%]", init)
        if not s then
          break
        end
        vim.api.nvim_buf_set_extmark(buf, link_ns, row - 1, s - 1, {
          virt_text = { { link_icon(url), "@org.hyperlink" } },
          virt_text_pos = "inline",
        })
        init = e + 1
      end
    end
  end
end

-- ------------------------------------------------------------------ setup ---

function M.setup()
  set_highlights()
  local group = vim.api.nvim_create_augroup("org_visuals", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      -- render-markdown redefines its groups on ColorScheme too; run after it.
      vim.schedule(set_highlights)
    end,
  })

  -- Agenda: highlight the cursor row across the full width.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "orgagenda",
    callback = function()
      vim.wo.cursorline = true
      vim.wo.cursorlineopt = "both"
      vim.wo.winhighlight = "CursorLine:OrgAgendaCursorLine"
    end,
  })

  -- Full-width bars on heading lines, computed only for visible lines on redraw.
  vim.api.nvim_set_decoration_provider(ns, {
    on_win = function(_, _, buf)
      return vim.bo[buf].filetype == "org"
    end,
    on_line = function(_, _, buf, row)
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1]
      local level = line and heading_level(line)
      if level then
        vim.api.nvim_buf_set_extmark(buf, ns, row, 0, {
          line_hl_group = "OrgHeadingBg" .. math.min(level, 8),
          ephemeral = true,
        })
      end
    end,
  })
end

-- Window-local fold options; called from after/ftplugin/org.lua so it runs
-- after orgmode's own ftplugin (which sets treesitter folding).
function M.attach()
  vim.opt_local.foldexpr = "v:lua.require'custom.org.visuals'.foldexpr(v:lnum)"
  vim.opt_local.foldtext = "v:lua.require'custom.org.visuals'.foldtext()"
  local fold_buf = vim.api.nvim_get_current_buf()
  vim.schedule(function()
    M.fold_leaves(fold_buf)
  end)

  -- Links: hide brackets/url (orgmode's conceal), raw on the cursor line.
  vim.opt_local.conceallevel = 2
  vim.opt_local.concealcursor = ""
  local buf = vim.api.nvim_get_current_buf()
  local group = vim.api.nvim_create_augroup("org_link_icons_" .. buf, { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "TextChanged", "TextChangedI", "CursorMoved", "CursorMovedI" }, {
    group = group,
    buffer = buf,
    callback = function()
      render_links(buf)
    end,
  })
  vim.api.nvim_create_autocmd("BufLeave", {
    group = group,
    buffer = buf,
    callback = function()
      -- Not current any more: show the icon on the line the cursor left.
      vim.schedule(function()
        render_links(buf)
      end)
    end,
  })
  render_links(buf)
end

return M

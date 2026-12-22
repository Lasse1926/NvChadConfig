-- nvim-orgmode setup plus local tweaks.
-- Capture templates: lua/custom/org/capture.lua
-- File shortcuts / <leader>of picker: lua/custom/orgfiles.lua

local M = {}

-- `:REFILE_DEFAULT: t` redirects a refile one level down:
--   "personal.org"       -> the level-1 heading with the property
--   "personal.org/Foo"   -> the direct child of Foo with the property
-- No match: lands where it would have anyway.
local function setup_refile_default()
  local Capture = require "orgmode.capture"
  local get_destination = Capture.get_destination

  local function find_default(headlines)
    for _, headline in ipairs(headlines) do
      if headline:get_property("REFILE_DEFAULT", false) then
        return headline
      end
    end
  end

  function Capture:get_destination()
    return get_destination(self):next(function(dest)
      if not (dest and dest.file) then
        return dest
      end
      local candidates
      if dest.headline then
        candidates = dest.headline:get_child_headlines()
      else
        candidates = vim.tbl_filter(function(h)
          return h:get_level() == 1
        end, dest.file:get_headlines())
      end
      dest.headline = find_default(candidates) or dest.headline
      return dest
    end)
  end
end

-- Wrap fn so `.` repeats it: routes the call through a dummy operator (g@l),
-- which Vim records as a change. Use with { expr = true }.
local function repeatable(fn)
  return function()
    _G.__org_repeat_fn = function()
      fn()
    end
    vim.go.operatorfunc = "v:lua.__org_repeat_fn"
    return "g@l"
  end
end

-- Buffer-local keymaps for org files.
local function setup_buffer_keymaps()
  vim.api.nvim_create_autocmd("FileType", {
    pattern = "org",
    callback = function(ev)
      -- <leader>oxp: checklist picker for the heading's properties
      -- (lua/custom/org/property_picker.lua).
      vim.keymap.set("n", "<leader>oxp", function()
        require("custom.org.property_picker").open()
      end, { buffer = ev.buf, desc = "org edit properties" })

      -- TODO inserts that add an inactive date line like capture's %u
      -- (lua/custom/org/insert.lua). Built-in oit/oiT are disabled in setup().
      local insert = require "custom.org.insert"
      vim.keymap.set("n", "<leader>oit", insert.todo, { buffer = ev.buf, desc = "org insert todo (with date)" })
      vim.keymap.set("n", "<leader>oiT", insert.todo_here, { buffer = ev.buf, desc = "org insert todo here (with date)" })
      vim.keymap.set("n", "<leader>oic", insert.child, { buffer = ev.buf, desc = "org insert child todo (with date)" })

      -- <leader>o$: archive subtree, dot-repeatable (built-in map disabled in setup()).
      vim.keymap.set("n", "<leader>o$", repeatable(function()
        require("orgmode").action "org_mappings.archive"
      end), { buffer = ev.buf, expr = true, desc = "org archive subtree (dot-repeatable)" })

      -- Visual > / <: demote / promote every heading in the selection by one level
      -- (uses orgmode's own >> / << so body indentation is adjusted too).
      local function shift_selected(action)
        return function()
          local s, e = vim.fn.line "v", vim.fn.line "."
          if s > e then
            s, e = e, s
          end
          vim.cmd "normal! \27" -- leave visual mode
          for lnum = s, e do
            if vim.fn.getline(lnum):match "^%*+%s" then
              vim.api.nvim_win_set_cursor(0, { lnum, 0 })
              require("orgmode").action(action)
            end
          end
          vim.api.nvim_win_set_cursor(0, { s, 0 })
          vim.cmd "normal! gv" -- keep selection so you can press > again
        end
      end
      vim.keymap.set("x", ">", shift_selected "org_mappings.do_demote", { buffer = ev.buf, desc = "org demote selected headings" })
      vim.keymap.set("x", "<", shift_selected "org_mappings.do_promote", { buffer = ev.buf, desc = "org promote selected headings" })
    end,
  })
end

-- Soft limit: warn on save when a top-level (*) heading has more than 1 NEXT
-- in its subtree (a NEXT on the top-level heading itself counts too).
local function setup_next_warning()
  vim.api.nvim_create_autocmd("BufWritePost", {
    pattern = "*.org",
    callback = function(ev)
      local order, current = {}, nil
      for i, l in ipairs(vim.api.nvim_buf_get_lines(ev.buf, 0, -1, false)) do
        if l:match "^%*%s" then
          local title = l:gsub("^%*%s+", ""):gsub("^%u+%s+", ""):gsub("%s+:[%w_@#%%:]+:%s*$", "")
          current = { title = title, lines = {} }
          table.insert(order, current)
        end
        if current and (l:match "^%*+%s+NEXT%s" or l:match "^%*+%s+NEXT$") then
          table.insert(current.lines, i)
        end
      end
      local msgs = {}
      for _, g in ipairs(order) do
        if #g.lines > 1 then
          table.insert(msgs, string.format("  %s: %d NEXT (lines %s)", g.title, #g.lines, table.concat(g.lines, ", ")))
        end
      end
      if #msgs > 0 then
        vim.notify(
          vim.fn.fnamemodify(ev.file, ":t") .. " - keep 1 NEXT per heading:\n" .. table.concat(msgs, "\n"),
          vim.log.levels.WARN
        )
      end
    end,
  })
end

-- "Next actions" agenda view (<leader>oa n): append the top-level heading
-- each NEXT belongs to, e.g. "work: NEXT Email Tom  ‹Project X›".
local function setup_next_agenda_parent()
  local TodosType = require "orgmode.agenda.types.todo"
  local build_line = TodosType._build_line
  function TodosType:_build_line(headline, metadata)
    local line = build_line(self, headline, metadata)
    if not (self.id and self.id:match "^n_") then
      return line
    end
    local ok, top = pcall(function()
      local h = headline
      while h:get_level() > 1 do
        h = h:get_parent_headline()
      end
      return h ~= headline and (h:get_title()) or nil
    end)
    if ok and top then
      -- Tags are right-aligned virtual text but still advance the column
      -- counter, so pull them off, add our token, then re-add them.
      local virt = {}
      for i = #line.tokens, 1, -1 do
        local t = line.tokens[i]
        if t.virt_text_pos then
          table.insert(virt, 1, table.remove(line.tokens, i))
          line.col_counter = line.col_counter - #t.content - (#line.tokens > 0 and #line.separator or 0)
        end
      end
      line:add_token(require("orgmode.agenda.view.token"):new { content = "‹" .. top .. "›", hl_group = "Comment" })
      for _, t in ipairs(virt) do
        line:add_token(t)
      end
    end
    return line
  end
end

function M.setup()
  require("orgmode").setup {
    org_agenda_files = "~/orgfiles/**/*",
    org_default_notes_file = "~/orgfiles/refile.org",
    -- Open files unfolded; visuals.attach() then folds only leaf headings
    -- (no child headings), so every heading stays visible.
    org_startup_folded = "showeverything",
    -- Virtual indent: body text shifts under its heading (file unchanged).
    org_startup_indented = true,
    org_todo_keywords = { "TODO", "NEXT", "|", "DONE", "CANCELLED" },
    org_capture_templates = require "custom.org.capture",
    -- Replaced by buffer maps in setup_buffer_keymaps (lua/custom/org/insert.lua).
    mappings = {
      org = {
        org_insert_todo_heading = false,
        org_insert_todo_heading_respect_content = false,
        org_archive_subtree = false,
      },
    },
    org_agenda_custom_commands = {
      n = {
        description = "Next actions",
        types = {
          { type = "tags_todo", match = "/NEXT", org_agenda_overriding_header = "Next actions" },
        },
      },
      -- Tree drawing/greying lives in lua/custom/org/agenda_tree.lua (keys off the "T_" view id).
      T = {
        description = "Todo tree",
        types = {
          { type = "tags_todo", match = "/TODO|NEXT", org_agenda_overriding_header = "Todo tree" },
        },
      },
    },
  }

  setup_refile_default()
  setup_buffer_keymaps()
  setup_next_warning()
  setup_next_agenda_parent()
  require("custom.org.todo_deps").setup()
  require("custom.org.agenda_tree").setup()
  require("custom.org.visuals").setup()

  vim.lsp.enable "org"
end

return M

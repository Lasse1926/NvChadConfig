-- <leader>ch: searchable list of every keymap (fzf-lua).
-- Each line: mode, keys, description, and where the mapping comes from
-- (plugin name, config file, or Neovim itself). Search matches all columns.
--   <CR>    run the mapping (normal-mode mappings only)
--   <C-o>   open the file that defines it
local M = {}

local MODES = { "n", "i", "x", "s", "o", "t", "c" }
local MODE_NAMES = { [" "] = "nvo", ["!"] = "ic", v = "v" }

local config_dir = vim.fs.normalize(vim.fn.stdpath "config")
local runtime_dir = vim.fs.normalize(vim.env.VIMRUNTIME)
local lazy_root = vim.fs.normalize(vim.fn.stdpath "data" .. "/lazy")

-- "mode\0raw keys" -> plugin name, for keys declared in lazy specs (`keys = {...}`).
-- Covers mappings whose plugin hasn't loaded yet (lazy's stub mappings).
local function lazy_keys()
  local result = {}
  local ok, config = pcall(require, "lazy.core.config")
  if not ok then
    return result
  end
  for name, plugin in pairs(config.plugins) do
    local keys = plugin._ and plugin._.handlers and plugin._.handlers.keys or {}
    for _, k in pairs(keys) do
      local modes = type(k.mode) == "table" and k.mode or { k.mode or "n" }
      for _, mode in ipairs(modes) do
        result[mode .. "\0" .. require("custom.keymap_sources").norm(vim.keycode(k.lhs))] = name
      end
    end
  end
  return result
end

-- Turn a file path into a readable source label.
local function label_for(path)
  path = vim.fs.normalize(path)
  if path:sub(1, #lazy_root + 1) == lazy_root .. "/" then
    return path:sub(#lazy_root + 2):match "^[^/]+" -- plugin folder name
  elseif path:sub(1, #config_dir + 1) == config_dir .. "/" then
    return path:sub(#config_dir + 2)
  elseif path:sub(1, #runtime_dir) == runtime_dir then
    return "neovim"
  end
  return vim.fn.fnamemodify(path, ":~")
end

-- Where a mapping was defined: { label, file, line }.
--   1. lazy spec `keys = {...}`      -> plugin name
--   2. recorded vim.keymap.set call  -> file + line (lua/custom/keymap_sources.lua)
--   3. Lua callback                  -> file where the function was written
--   4. script id                     -> Vimscript-defined maps
--   5. otherwise                     -> Neovim's own defaults
local function source_of(map, raw, buf, from_lazy)
  if from_lazy then
    return { label = from_lazy }
  end

  local recorded = require("custom.keymap_sources").sources
  local rec = recorded[require("custom.keymap_sources").key(map.mode, raw, buf)]
  if rec then
    return { label = label_for(rec.file), file = rec.file, line = rec.line }
  end

  if map.callback then
    local info = debug.getinfo(map.callback, "S")
    local src = info and info.source or ""
    local file = src:sub(1, 1) == "@" and src:sub(2) or nil
    if file and vim.uv.fs_stat(file) then
      return { label = label_for(file), file = file, line = info.linedefined }
    end
    return { label = "neovim" } -- built into the nvim binary
  end

  -- Vimscript maps: Neovim stores the script id (sid) and line.
  if map.sid and map.sid > 0 then
    local info = vim.fn.getscriptinfo({ sid = map.sid })[1]
    if info and info.name then
      local file = vim.fn.expand(info.name)
      return { label = label_for(file), file = file, line = map.lnum }
    end
  end
  return { label = "neovim" }
end

local function display_keys(raw)
  local keys = vim.fn.keytrans(raw)
  local leader = vim.g.mapleader and vim.fn.keytrans(vim.g.mapleader) or nil
  if leader and leader ~= "" and keys:sub(1, #leader) == leader then
    keys = "<leader>" .. keys:sub(#leader + 1)
  end
  return keys
end

local function collect(buf)
  if not buf or buf == 0 then
    buf = vim.api.nvim_get_current_buf()
  end
  local by_lazy = lazy_keys()
  local seen, items = {}, {}

  local function add(map, is_buffer)
    local raw = map.lhsraw or vim.keycode(map.lhs)
    if map.lhs:find("<Plug>", 1, true) or map.lhs:find("<SNR>", 1, true) then
      return -- internal <Plug>/<SNR> maps
    end
    if map.desc == "which_key_ignore" then
      return
    end
    local id = map.mode .. "\0" .. raw .. (is_buffer and "\0b" or "")
    if seen[id] then
      return
    end
    seen[id] = true
    local src = source_of(map, raw, is_buffer and buf or nil, by_lazy[(map.mode == " " and "n" or map.mode) .. "\0" .. require("custom.keymap_sources").norm(raw)])
    table.insert(items, {
      mode = MODE_NAMES[map.mode] or map.mode,
      raw_mode = map.mode,
      keys = display_keys(raw),
      raw = raw,
      desc = map.desc or (map.rhs and map.rhs ~= "" and map.rhs) or "",
      source = src.label .. (is_buffer and " (buffer)" or ""),
      file = src.file,
      line = src.line,
    })
  end

  for _, mode in ipairs(MODES) do
    for _, map in ipairs(vim.api.nvim_buf_get_keymap(buf, mode)) do
      add(map, true)
    end
    for _, map in ipairs(vim.api.nvim_get_keymap(mode)) do
      add(map, false)
    end
  end

  table.sort(items, function(a, b)
    if a.keys:lower() ~= b.keys:lower() then
      return a.keys:lower() < b.keys:lower()
    end
    return a.mode < b.mode
  end)
  return items
end

local function pad(s, width)
  local w = vim.fn.strdisplaywidth(s)
  if w > width then
    return vim.fn.strcharpart(s, 0, width - 1) .. "…"
  end
  return s .. string.rep(" ", width - w)
end

function M.open()
  local buf = vim.api.nvim_get_current_buf()
  local items = collect(buf)
  local fzf = require "fzf-lua"
  local ansi = fzf.utils.ansi_codes

  local lines, lookup = {}, {}
  for i, it in ipairs(items) do
    local line = table.concat({
      ansi.blue(pad(it.mode, 4)),
      ansi.yellow(pad(it.keys, 22)),
      pad(it.desc, 56),
      ansi.grey(it.source),
    }, " ")
    lines[i] = line
    -- fzf hands back the line without colors; key the lookup on that
    lookup[fzf.utils.strip_ansi_coloring(line)] = it
  end

  fzf.fzf_exec(lines, {
    prompt = "Keymaps> ",
    winopts = { title = " Cheatsheet ", preview = { hidden = true } },
    fzf_opts = { ["--no-multi"] = true },
    actions = {
      ["enter"] = {
        fn = function(selected)
          local it = selected and lookup[selected[1]]
          if not it then
            return
          end
          if it.raw_mode ~= "n" and it.raw_mode ~= " " then
            vim.notify("Cheatsheet: only normal-mode mappings can be run from here", vim.log.levels.INFO)
            return
          end
          vim.api.nvim_feedkeys(it.raw, "m", false)
        end,
        header = "run",
      },
      ["ctrl-o"] = {
        fn = function(selected)
          local it = selected and lookup[selected[1]]
          if not it or not it.file then
            vim.notify("Cheatsheet: no source file known for this mapping", vim.log.levels.INFO)
            return
          end
          vim.cmd.edit(vim.fn.fnameescape(it.file))
          if it.line and it.line > 0 then
            vim.api.nvim_win_set_cursor(0, { it.line, 0 })
          end
        end,
        header = "open source",
      },
    },
  })
end

M._collect = collect -- for testing

return M

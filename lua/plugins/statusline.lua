-- Statusline: mini.statusline with a custom layout.
--   NORMAL │  main +2 ~1 │ path/to/file [+]   indexing 40%   E1 W2 │ lua_ls │ nvim │ 42:7%4

-- LSP progress ("indexing 40%"), shown in the middle while a server works.
local progress = ""
local clear_timer = vim.uv.new_timer()

local function on_progress(args)
  local value = args.data and args.data.params and args.data.params.value
  if type(value) ~= "table" then
    return
  end
  if value.kind == "end" then
    -- keep the final message visible briefly, then clear it
    progress = (value.title or ""):gsub("%%", "%%%%")
    clear_timer:stop()
    clear_timer:start(1500, 0, vim.schedule_wrap(function()
      progress = ""
      vim.cmd.redrawstatus()
    end))
  else
    clear_timer:stop()
    local parts = { value.title, value.message }
    local text = table.concat(vim.tbl_filter(function(s) return s and s ~= "" end, parts), " ")
    text = text:gsub("%%", "%%%%") -- escape % from the server for the statusline
    if value.percentage then
      text = text .. " " .. value.percentage .. "%%" -- %% = literal % in a statusline
    end
    progress = text
  end
  vim.cmd.redrawstatus()
end

-- Names of the language servers attached to the current buffer.
local function lsp_names()
  local names = {}
  for _, client in ipairs(vim.lsp.get_clients { bufnr = 0 }) do
    table.insert(names, client.name)
  end
  return table.concat(names, ", ")
end

local function cwd_name()
  return vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
end

return {
  "nvim-mini/mini.statusline",
  version = "*",
  lazy = false,
  config = function()
    local sl = require "mini.statusline"

    vim.api.nvim_create_autocmd("LspProgress", { callback = on_progress })
    vim.api.nvim_create_autocmd({ "LspAttach", "LspDetach" }, {
      callback = vim.schedule_wrap(function() vim.cmd.redrawstatus() end),
    })

    sl.setup {
      use_icons = true,
      content = {
        active = function()
          local mode, mode_hl = sl.section_mode { trunc_width = 120 }
          local git = sl.section_git { trunc_width = 40 }
          -- hide the diff part ("-") when the file has no git changes
          local diff = (vim.b.gitsigns_status or "") ~= "" and sl.section_diff { trunc_width = 75 } or ""
          local diagnostics = sl.section_diagnostics { trunc_width = 75 }
          local filename = sl.section_filename { trunc_width = 140 }
          -- how far through the file: g = first line, G = last line, else 0-9 (tenths, rounded down)
          local cur, last = vim.fn.line ".", vim.fn.line "$"
          local pos
          if cur == last then
            pos = "G"
          elseif cur == 1 then
            pos = "g"
          else
            pos = tostring(math.min(9, math.floor(cur / last * 10)))
          end
          local location = "%l:%v%%" .. pos -- %% = literal %

          return sl.combine_groups {
            { hl = mode_hl, strings = { mode } },
            { hl = "MiniStatuslineDevinfo", strings = { git, diff } },
            "%<", -- truncate from here when the window is narrow
            { hl = "MiniStatuslineFilename", strings = { filename } },
            "%=",
            { hl = "MiniStatuslineFilename", strings = { progress } },
            "%=",
            { hl = "MiniStatuslineDevinfo", strings = { diagnostics, lsp_names() } },
            { hl = "MiniStatuslineFileinfo", strings = { cwd_name() } },
            { hl = mode_hl, strings = { location } },
          }
        end,
      },
    }
  end,
}

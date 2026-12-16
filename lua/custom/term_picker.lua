-- <leader>pt: fzf-lua picker over open terminals.
-- Snacks terminals (<A-i>/<A-h>/<A-v>) reopen in their own position;
-- plain :terminal buffers open in the current window.
local M = {}

local function collect()
  local result = {} -- bufnr -> snacks.win or false
  for _, t in ipairs(Snacks.terminal.list()) do
    result[t.buf] = t
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" and result[buf] == nil then
      result[buf] = false
    end
  end
  return result
end

-- Same close key as the buffers picker (<C-d> in the telescope profile).
local CLOSE_KEY = "ctrl-d"

-- Rebuilt on every (re)load so closed terminals drop out of the list.
local function build()
  local entries, lookup = {}, {}
  for buf, win in pairs(collect()) do
    if vim.api.nvim_buf_is_valid(buf) then
      local name = vim.api.nvim_buf_get_name(buf)
      local where = win and (" (" .. (win.opts.position or "float") .. ")") or ""
      local label = string.format("[%d] %s%s", buf, name ~= "" and name or "<terminal>", where)
      table.insert(entries, label)
      lookup[label] = { buf = buf, win = win }
    end
  end
  table.sort(entries)
  return entries, lookup
end

function M.pick()
  local entries, lookup = build()
  if #entries == 0 then
    vim.notify("No terminal buffers are open or hidden", vim.log.levels.INFO)
    return
  end

  require("fzf-lua").fzf_exec(function(cb)
    entries, lookup = build()
    for _, e in ipairs(entries) do
      cb(e)
    end
    cb(nil)
  end, {
    prompt = "Pick Term> ",
    winopts = { title = " Pick Term ", width = 0.5, height = 0.4, preview = { hidden = true } },
    actions = {
      ["enter"] = function(selected)
        local entry = selected and selected[1] and lookup[selected[1]]
        if not entry or vim.fn.bufwinid(entry.buf) ~= -1 then
          return -- nothing picked, or already visible
        end
        if entry.win then
          entry.win:show()
        else
          vim.api.nvim_set_current_buf(entry.buf)
        end
      end,
      [CLOSE_KEY] = {
        fn = function(selected)
          for _, label in ipairs(selected or {}) do
            local entry = lookup[label]
            if entry and vim.api.nvim_buf_is_valid(entry.buf) then
              -- force: also stops the running shell
              vim.api.nvim_buf_delete(entry.buf, { force = true })
            end
          end
        end,
        reload = true,
        header = "close",
      },
    },
  })
end

return M

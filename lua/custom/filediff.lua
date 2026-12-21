-- Diff the current buffer against a file picked with fzf-lua, side by side.

local M = {}

function M.pick_and_diff()
  -- Only normal file buffers.
  if vim.bo.buftype ~= "" then
    vim.notify("Diff: not available for this buffer type", vim.log.levels.WARN)
    return
  end

  local fzf = require "fzf-lua"
  local origin_win = vim.api.nvim_get_current_win()

  fzf.files {
    prompt = "Diff against> ",
    fzf_opts = { ["--multi"] = false },
    actions = {
      ["enter"] = function(selected, opts)
        if not selected or not selected[1] then
          return
        end

        -- Strips devicons, ANSI colouring and any :line:col suffix.
        local entry = fzf.path.entry_to_file(selected[1], opts)

        -- Reuse the buffer if the file is already open.
        local target = entry.bufnr
        if not target then
          local file = entry.path
          if not file or #file == 0 then
            return
          end
          if not fzf.path.is_absolute(file) then
            file = fzf.path.join { opts.cwd or opts._cwd or vim.uv.cwd(), file }
          end
          -- Deliberately not path.normalize()'d: it rewrites \ to / on Windows,
          -- which would reduce the chance of matching an already-open buffer.
          target = vim.fn.bufadd(file)
        end
        if target == 0 then
          return
        end

        if vim.api.nvim_win_is_valid(origin_win) then
          vim.api.nvim_set_current_win(origin_win)
        end

        if target == vim.api.nvim_get_current_buf() then
          vim.notify("Diff: that's the current file", vim.log.levels.INFO)
          return
        end

        vim.cmd "diffthis"
        vim.cmd "vsplit" -- picked file on the right
        vim.bo[target].buflisted = true
        vim.api.nvim_win_set_buf(0, target)
        vim.cmd "diffthis"
      end,
    },
  }
end

return M

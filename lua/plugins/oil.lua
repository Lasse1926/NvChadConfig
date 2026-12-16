-- oil.nvim: directories open as editable buffers (dired-style).
-- Rename/move/create/delete by editing lines, then :w to apply.
--   <CR> open   -   parent dir   _  cwd   g.  toggle hidden   g?  help

-- oil URLs look like oil:///C/Users/...; turn them into OS paths.
local function url_to_path(url)
  local _, path = require("oil.util").parse_url(url)
  return path and require("oil.fs").posix_to_os_path(path) or url
end

return {
  "stevearc/oil.nvim",
  lazy = false, -- must load at startup to take over `nvim <dir>`
  opts = {
    default_file_explorer = true, -- replaces netrw
    view_options = { show_hidden = true },
    float = { padding = 4, max_width = 0.8, max_height = 0.8 },
  },
  keys = {
    { "-", "<cmd>Oil<CR>", desc = "Oil | Open parent directory" },
    { "<leader>-", function() require("oil").toggle_float() end, desc = "Oil | Floating window" },
  },
  init = function()
    -- After oil renames/moves files, let language servers update imports.
    vim.api.nvim_create_autocmd("User", {
      pattern = "OilActionsPost",
      callback = function(event)
        for _, action in ipairs(event.data.actions or {}) do
          if action.type == "move" then
            Snacks.rename.on_rename_file(url_to_path(action.src_url), url_to_path(action.dest_url))
          end
        end
      end,
    })
  end,
}

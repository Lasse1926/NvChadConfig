local M = {}

local wiki_path = vim.fn.expand("~/vimwiki")

local function normalize(path)
  return vim.fs.normalize(path)
end

-- The snacks explorer follows the working directory on its own.
local function set_root(path)
  vim.cmd("cd " .. path)
end

function M.open_wiki()
  set_root(wiki_path)
  vim.cmd("edit " .. wiki_path .. "/index.md")
end

function M.open_project()
  local project_path = vim.fn.getcwd()

  set_root(project_path)
end

function M.setup()
  vim.keymap.set("n", "<leader>ww", M.open_wiki, { desc = "Wiki | Open workspace" })
  vim.keymap.set("n", "<leader>wt", M.open_project, { desc = "Wiki | Open project" })

  local last_state = nil

  vim.api.nvim_create_autocmd({ "BufEnter", "BufWinEnter" }, {
    callback = function()
      local file = vim.api.nvim_buf_get_name(0)
      if file == "" then return end

      file = normalize(file)
      local wiki = normalize(wiki_path)

      if file:sub(1, #wiki) == wiki then
        if last_state ~= "wiki" then
          last_state = "wiki"
          set_root(wiki)
        end
      else
        if last_state ~= "project" then
          last_state = "project"
          set_root(vim.fn.getcwd())
        end
      end
    end,
  })
end

return M

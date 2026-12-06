local M = {}

local function css_arg_if_exists(css_path)
  if vim.loop.fs_stat(css_path) then
    return { "--css", css_path }
  end
  return {}
end

function M.setup()
  require("pandoc").setup({
    default = {
      output = "%s.html",
      args = {
        { "--standalone" },
        { "--toc" },
      },
    },
  })

  -- HTML build (vimhtml.yaml)
  vim.keymap.set("n", "<leader>ph", function()
    local file = vim.fn.expand("%:p")
    local dir = vim.fn.expand("%:p:h")
    local css = dir .. "/style.css"

    local cmd = {
      "pandoc",
      file,
      "--defaults=vimhtml.yaml",
      "--output", file:gsub("%.md$", ".html"),
      "-s",
    }

    vim.list_extend(cmd, css_arg_if_exists(css))

    vim.fn.jobstart(cmd, { detach = true })
  end, { desc = "Pandoc | Export HTML" })

  -- HTML build of the visual selection (vimhtml.yaml)
  -- Output: <name>-<first-heading-slug>.html next to the source file
  vim.keymap.set("x", "<leader>ph", function()
    local s, e = vim.fn.line("v"), vim.fn.line(".")
    if s > e then s, e = e, s end
    vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)

    local lines = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
    local dir = vim.fn.expand("%:p:h")
    local name = vim.fn.expand("%:t:r")

    local heading
    for _, l in ipairs(lines) do
      heading = l:match("^#+%s+(.-)%s*$")
      if heading then break end
    end
    local slug = heading and heading:lower():gsub("[^%w]+", "-"):gsub("^-+", ""):gsub("-+$", "") or ""
    if slug == "" then slug = "selection" end
    local out = dir .. "/" .. name .. "-" .. slug .. ".html"

    local cmd = {
      "pandoc",
      "--from", "markdown",
      "--defaults=vimhtml.yaml",
      "--resource-path", dir,
      "--metadata", "pagetitle=" .. (heading or name),
      "--output", out,
      "-s",
    }
    vim.list_extend(cmd, css_arg_if_exists(dir .. "/style.css"))

    vim.system(cmd, { stdin = table.concat(lines, "\n") }, function(res)
      vim.schedule(function()
        if res.code == 0 then
          vim.notify("Pandoc: wrote " .. out)
        else
          vim.notify("Pandoc failed:\n" .. (res.stderr or ""), vim.log.levels.ERROR)
        end
      end)
    end)
  end, { desc = "Pandoc | Export selection to HTML" })

  -- Slides build (slides.yaml + revealjs)
  vim.keymap.set("n", "<leader>ps", function()
    local file = vim.fn.expand("%:p")
    local out = file:gsub("%.md$", ".html")
    local dir = vim.fn.expand("%:p:h")
    local css = dir .. "/style.css"

    local cmd = {
      "pandoc",
      file,
      "--defaults=slides.yaml",
      "-t", "revealjs",
      "--output", out,
      "-s",
    }

    vim.list_extend(cmd, css_arg_if_exists(css))

    vim.fn.jobstart(cmd, { detach = true })
  end, { desc = "Pandoc | Export Slides" })
end

M.setup()

return M

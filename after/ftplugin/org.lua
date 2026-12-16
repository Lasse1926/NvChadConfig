-- Custom fold boundaries + colored fold line (lua/custom/org/visuals.lua).
require("custom.org.visuals").attach()

-- Text object `ic`: heading content only (no headline, stops at next heading)
local function select_heading_content()
  local head = vim.fn.line "."
  while head > 0 and not vim.fn.getline(head):match "^%*+ " do
    head = head - 1
  end
  if head == 0 then
    return
  end

  local last_line = vim.fn.line "$"
  local stop = head + 1
  while stop <= last_line and not vim.fn.getline(stop):match "^%*+ " do
    stop = stop + 1
  end
  stop = stop - 1
  while stop > head and vim.fn.getline(stop):match "^%s*$" do
    stop = stop - 1
  end
  if stop <= head then
    return
  end

  vim.cmd("normal! " .. (head + 1) .. "GV" .. stop .. "G")
end

vim.keymap.set({ "x", "o" }, "ic", select_heading_content, { buffer = true, desc = "Org | Inner heading content" })

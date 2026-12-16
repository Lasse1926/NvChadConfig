-- Odin. Not from Mason: binaries live in your user folder.
local home = vim.env.USERPROFILE

return {
  cmd = { home .. "/.lsp/ols/ols-x86_64-pc-windows-msvc.exe" },
  settings = {
    odin_command = home .. "/.odin/odin.exe",
  },
}

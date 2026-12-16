-- Godot's built-in language server, reached over TCP through ncat.
-- The port can be overridden with the GDScript_Port environment variable.
local port = os.getenv "GDScript_Port" or "6005"

return {
  cmd = { "ncat", "127.0.0.1", port },
  filetypes = { "gd", "gdscript", "gdshader" },
  root_markers = { "project.godot", ".git" },
}

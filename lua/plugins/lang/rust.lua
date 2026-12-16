-- Rust: rustaceanvim starts and configures rust-analyzer itself
-- (do not add rust_analyzer to vim.lsp.enable). rust-analyzer comes from
-- rustup's default toolchain (currently nightly).
--   :RustLsp runnables / testables / expandMacro / explainError / ...
return {
  "mrcjkb/rustaceanvim",
  version = "^9",
  lazy = false, -- the plugin lazy-loads itself on rust files
}

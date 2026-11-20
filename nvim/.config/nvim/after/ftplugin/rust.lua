-- Rust 项目的完整类型检查交给 :make（增量诊断仍由 rust-analyzer 负责）。
-- --message-format=short 输出 file:line:col: severity: msg，
-- 与 Vim 默认 errorformat 完全匹配，:make 后错误直接进 quickfix。
vim.opt_local.makeprg = 'cargo check --message-format=short'

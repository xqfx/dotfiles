-- blink.cmp：Neovim 0.12 原生 vim.pack 安装
-- 用 Lua 模糊匹配器（纯离线、不下载二进制，避免启动卡住）
vim.pack.add({
  'https://github.com/saghen/blink.lib',
  'https://github.com/saghen/blink.cmp',
})

require('blink.cmp').setup({
  keymap = { preset = 'default' },
  completion = { documentation = { auto_show = false } },
  sources = {
    default = { 'lsp', 'path', 'snippets', 'buffer' },
    -- Rust 里 buffer 源会把结构体名等文件内单词混进来，干扰字段补全，去掉
    per_filetype = { rust = { 'lsp', 'snippets' } },
  },
  fuzzy = { implementation = 'lua' },
})

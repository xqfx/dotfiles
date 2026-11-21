-- 必须在任何 <leader> 映射之前设置（插件在 require('plugins') 时才建映射）
vim.g.mapleader = " "

local map = vim.keymap.set
map("i","jk","<Esc>")

map("n","<leader>w","<cmd>w<CR>")
map("n","<leader>c","<cmd>cclose<CR>")

map("n","gd",vim.lsp.buf.definition,{ desc = "go to definition" })

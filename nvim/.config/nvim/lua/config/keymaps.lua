-- 必须在任何 <leader> 映射之前设置（插件在 require('plugins') 时才建映射）
vim.g.mapleader = " "

local map = vim.keymap.set
map("i","jk","<Esc>")

vim.keymap.set("n","]q","<cmd>cnext<CR>")
vim.keymap.set("n","[q","<cmd>cprev<CR>")


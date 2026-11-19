local opt = vim.opt

-- 开启真彩色
opt.termguicolors = true

-- 开启语法高亮
vim.cmd('syntax on')

-- 开启文件类型检测、插件和缩进
vim.cmd('filetype plugin indent on')

opt.number = true
opt.relativenumber = true
opt.cursorline = true

-- 缩进与制表符
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
-- opt.smartindent = true  -- treesitter 的 indentexpr已经启用

-- 搜索和替换
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = true
opt.incsearch = true

opt.swapfile = false -- 禁用交换文件
opt.backup = false   -- 禁用备份文件

-- 用rg 代替默认的grep
opt.grepprg = "rg --vimgrep --smart-case"
opt.grepformat = "%f:%l:%c:%m"

vim.opt.quickfixtextfunc = nil       --默认格式
vim.opt.makeprg = "make"

-- 同步系统剪贴板（Wayland 需要 wl-clipboard，已安装）
-- vim.opt.clipboard = "unnamedplus"             

# My Dotfiles

GNU Stow 
~dotfiles/
└──nvim/.config/nvim/
    ├── after
    │   └── ftplugin
    │       └── lua.lua
    ├── init.lua
    ├── lua
    │   ├── config
    │   │   ├── autocmds.lua
    │   │   ├── keymaps.lua
    │   │   └── options.lua
    │   └── plugins
    │       ├── init.lua
    │       ├── neogit.lua
    │       ├── tokyonight.lua
    │       └── treesitter.lua
    └── nvim-pack-lock.json

## 📂 包含的配置

*   **Neovim** (`~/.config/nvim`)
    *   使用 Neovim 0.12+ 内置的 `vim.pack` 作为插件管理器（无外部依赖）。
    *   极简 LSP-Free C 语言开发流：原生 `:make` + Quickfix。
    *   原生搜索替换：`rg` (ripgrep) + Quickfix 批量操作。
    *   主题：TokyoNight。
    *   集成 Neogit 进行 Git 可视化管理。
    *   Treesitter 

## 🛠️ 部署方法 (基于 GNU Stow)

本仓库使用 `stow` 来管理配置文件软链接。

### 1. 安装 Stow 和 依赖
```bash
# 以 Debian/Ubuntu 为例
sudo apt install stow ripgrep git

:.! 可以直接将shell的输出打印到nvim中

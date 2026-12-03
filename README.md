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
    *   主题：gruber-dark。
    *   集成 Neogit 进行 Git 可视化管理。
    *   Treesitter 

*   **i3 / i3status** (`~/.config/i3`、`~/.config/i3status`)
    *   i3 快捷键，以及截图、屏幕亮度、MPRIS 媒体键脚本。
    *   i3status 状态栏：网速、电量、温度、CPU、内存、音量、时间。
    *   使用 `~/.xsessionrc` 给图形会话补 PATH（cargo、local/bin、~/opt/*/bin）。
    *	lock.sh 设置锁屏壁纸

*   **Emacs** (`~/.emacs.d`)
    *   Emacs 30.1 + native-comp + tree-sitter，`rust-ts-mode` 编辑 Rust。
    *   `tree-sitter/` 下的语法库是编译产物，不入库（需按 Emacs ABI 自行编译）。

## 🛠️ 部署方法 (基于 GNU Stow)

本仓库使用 `stow` 来管理配置文件软链接。

### 1. 安装 Stow 和 依赖
```bash
# 以 Debian/Ubuntu 为例
sudo apt install stow ripgrep git
```

### 2. 部署

```bash
cd ~/dotfiles
stow nvim emacs i3
```

`i3` 包同时管理 `~/.config/i3` 和 `~/.config/i3status`。

### 3. i3 依赖

```bash
sudo apt install i3 i3status i3lock xss-lock dex alacritty dmenu \
  fcitx5 scrot xclip xinput feh wireplumber
```

> 配置里的触摸板名（`SynPS/2 Synaptics TouchPad`）、网卡名（`wlp8s0` / `enp9s0`）、
> 背光设备（`intel_backlight`）、电池（`BAT1`）是按 Lenovo Y50-70 写的，换机器需要改。

:.! 可以直接将shell的输出打印到nvim中

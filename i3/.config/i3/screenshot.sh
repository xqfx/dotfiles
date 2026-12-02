#!/bin/sh
# 截图并自动复制到剪贴板
# 用法: screenshot.sh full | area | window
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
file="$dir/$(date +%Y-%m-%d-%H%M%S).png"

case "$1" in
    area)   set -- -s -f ;;   # 鼠标框选（冻结画面）
    window) set -- -u ;;      # 当前焦点窗口
    *)      set -- ;;         # 全屏
esac

# -z: 不响提示音
if ! scrot -z "$@" "$file"; then
    exit 1
fi

# 复制到系统剪贴板（image/png）
xclip -selection clipboard -t image/png -i "$file"

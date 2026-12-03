#!/bin/sh
# i3 锁屏背景
#
# 换锁屏壁纸：把图片放到 ~/Pictures/lockscreen.png（jpg/jpeg/webp 也支持），
# 会自动转成 PNG 并按屏幕分辨率裁剪铺满。
# 没有该文件时使用深色纯色背景。

set -e

BASE="$HOME/Pictures/lockscreen"
OUT="$HOME/.cache/i3lock-bg.png"

img=""
for f in "$BASE".png "$BASE".jpg "$BASE".jpeg "$BASE".webp; do
	if [ -f "$f" ]; then
		img="$f"
		break
	fi
done

mkdir -p "$HOME/.cache"

if [ -n "$img" ]; then
	# 取当前屏幕分辨率，按“铺满并居中裁剪”处理，避免拉伸变形
	RES="$(xrandr --current 2>/dev/null | awk '/\*/{print $1; exit}')"
	[ -n "$RES" ] || RES="1920x1080"

	magick "$img" -auto-orient \
		-resize "${RES}^" -gravity center -extent "$RES" \
		"$OUT"

	exec i3lock -i "$OUT" --nofork
else
	exec i3lock -c 1a1a1e --nofork
fi

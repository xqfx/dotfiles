#!/bin/sh
# 屏幕亮度控制（无需 root）
# 用法: brightness.sh up | down | set <1-100>
# 通过 systemd-logind 的 SetBrightness 写入，普通用户对当前会话有效。
BL=/sys/class/backlight/intel_backlight
max=$(cat "$BL/max_brightness" 2>/dev/null) || exit 1
cur=$(cat "$BL/brightness" 2>/dev/null) || exit 1

step=$((max / 20))          # 每次 5%
[ "$step" -lt 1 ] && step=1

case "$1" in
  up)   target=$((cur + step)) ;;
  down) target=$((cur - step)) ;;
  set)  target=$((max * $2 / 100)) ;;
  *)    exit 1 ;;
esac

[ "$target" -lt 1 ] && target=1
[ "$target" -gt "$max" ] && target=$max

dbus-send --system --print-reply \
  --dest=org.freedesktop.login1 /org/freedesktop/login1/session/auto \
  org.freedesktop.login1.Session.SetBrightness \
  string:backlight string:intel_backlight "uint32:$target" >/dev/null 2>&1

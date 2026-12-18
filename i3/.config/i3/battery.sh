#!/bin/sh
# Lenovo Y50-70 电池保养模式切换
# 用法: battery.sh on|off|toggle|status
#
# 依赖:
#   - /usr/local/bin/battery-conservation   (root 小工具，写 conservation_mode)
#   - /etc/sudoers.d/battery-conservation   (只对该工具免密)
#
# 安装: sudo bash /tmp/opencode/setup-battery.sh

F=/sys/devices/pci0000:00/0000:00:1f.0/PNP0C09:00/VPC2004:00/conservation_mode
HELPER=/usr/local/bin/battery-conservation

notify() {
    if command -v dunstify >/dev/null 2>&1; then
        dunstify -a battery -t 2500 -r 9911 "电池保养" "$1" >/dev/null 2>&1
    elif command -v notify-send >/dev/null 2>&1; then
        notify-send -t 2500 "电池保养" "$1" >/dev/null 2>&1
    fi
}

state() { cat "$F" 2>/dev/null; }

setmode() {
    if sudo -n "$HELPER" "$1" 2>/dev/null; then
        if [ "$1" = 1 ]; then
            notify "已开启保养模式（充电限制约 60%）"
        else
            notify "已关闭保养模式（将充到 100%）"
        fi
    else
        notify "切换失败：请先运行 sudo bash /tmp/opencode/setup-battery.sh"
    fi
}

case "$1" in
    status)
        if [ "$(state)" = "1" ]; then
            echo "保养模式（约60%）"
        else
            echo "正常（100%）"
        fi
        ;;
    on)     setmode 1 ;;
    off)    setmode 0 ;;
    toggle)
        if [ "$(state)" = "1" ]; then
            setmode 0
        else
            setmode 1
        fi
        ;;
    *)
        echo "用法: $0 on|off|toggle|status" >&2
        exit 2
        ;;
esac

#!/bin/sh
# mpv IPC 控制脚本（替代 MPRIS，mpv 无原生 MPRIS 支持）
# 用法: mpv-ctl.sh playpause|play|pause|next|prev|stop
# 通过向 mpv 的 IPC Unix socket 发送命令来控制播放
socket="/home/x/.cache/mpv/mpv-ipc.sock"

# socket 不存在说明 mpv 没开 IPC 或没在运行，直接退出
[ ! -S "$socket" ] && exit 0

case "$1" in
  playpause) cmd='cycle pause' ;;
  play)      cmd='set pause no' ;;
  pause)     cmd='set pause yes' ;;
  next)      cmd='playlist-next' ;;
  prev)      cmd='playlist-prev' ;;
  stop)      cmd='quit' ;;
  *) exit 1 ;;
esac

# 向 socket 发送命令；-T 2 表示 2 秒后超时退出，避免阻塞
printf '%s\n' "$cmd" | socat -T 2 - UNIX-CONNECT:"$socket" 2>/dev/null

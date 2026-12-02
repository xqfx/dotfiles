#!/bin/sh
# MPRIS 媒体键控制（无需安装 playerctl，使用 dbus-send）
# 用法: mpris.sh playpause|play|pause|next|prev|stop|status
action=$1

names=$(dbus-send --session --print-reply --dest=org.freedesktop.DBus \
  /org/freedesktop/DBus org.freedesktop.DBus.ListNames 2>/dev/null |
  grep -o 'org\.mpris\.MediaPlayer2\.[A-Za-z0-9._-]*' | sort -u |
  grep -v '^org\.mpris\.MediaPlayer2\.playerctld$')

[ -z "$names" ] && exit 0

# 优先选择正在播放的播放器
pick=""
for n in $names; do
  [ -z "$pick" ] && pick=$n
  st=$(dbus-send --session --print-reply --dest="$n" /org/mpris/MediaPlayer2 \
         org.freedesktop.DBus.Properties.Get \
         string:org.mpris.MediaPlayer2.Player string:PlaybackStatus 2>/dev/null)
  case "$st" in
    *Playing*) pick=$n; break ;;
  esac
done

case "$action" in
  playpause) method=PlayPause ;;
  play)      method=Play ;;
  pause)     method=Pause ;;
  next)      method=Next ;;
  prev)      method=Previous ;;
  stop)      method=Stop ;;
  status)
    dbus-send --session --print-reply --dest="$pick" /org/mpris/MediaPlayer2 \
      org.freedesktop.DBus.Properties.Get \
      string:org.mpris.MediaPlayer2.Player string:PlaybackStatus 2>/dev/null |
      grep -o 'Playing\|Paused\|Stopped'
    exit 0 ;;
  *) exit 1 ;;
esac

dbus-send --session --dest="$pick" /org/mpris/MediaPlayer2 \
  org.mpris.MediaPlayer2.Player."$method" >/dev/null 2>&1

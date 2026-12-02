#!/bin/sh
# 实时网速：每秒统计默认路由接口的收/发速率，写入文件供 i3status 的 read_file 模块读取
OUT="${XDG_CACHE_HOME:-$HOME/.cache}/i3status-net"
PIDF="${XDG_RUNTIME_DIR:-/tmp}/i3status-net.pid"
mkdir -p "$(dirname "$OUT")"

# 防止重复启动
if [ -f "$PIDF" ] && kill -0 "$(cat "$PIDF")" 2>/dev/null; then
    exit 0
fi
echo $$ > "$PIDF"
trap 'rm -f "$PIDF" "$OUT"' EXIT

fmt() {
    v=$1
    [ "$v" -lt 0 ] && v=0
    if [ "$v" -ge 1048576 ]; then
        printf '%d.%dM' $((v / 1048576)) $(( (v % 1048576) * 10 / 1048576 ))
    elif [ "$v" -ge 1024 ]; then
        printf '%dK' $((v / 1024))
    else
        printf '%dB' "$v"
    fi
}

printf 'D 0B U 0B' > "$OUT"

while :; do
    IF=$(ip route show default 2>/dev/null | awk '{print $5; exit}')
    [ -z "$IF" ] && IF=wlp8s0

    r1=$(cat "/sys/class/net/$IF/statistics/rx_bytes" 2>/dev/null) || r1=0
    t1=$(cat "/sys/class/net/$IF/statistics/tx_bytes" 2>/dev/null) || t1=0
    n1=$(date +%s%N)

    sleep 1

    r2=$(cat "/sys/class/net/$IF/statistics/rx_bytes" 2>/dev/null) || r2=0
    t2=$(cat "/sys/class/net/$IF/statistics/tx_bytes" 2>/dev/null) || t2=0
    n2=$(date +%s%N)

    ms=$(( (n2 - n1) / 1000000 ))
    [ "$ms" -le 0 ] && ms=1000

    rx=$(( (r2 - r1) * 1000 / ms ))
    tx=$(( (t2 - t1) * 1000 / ms ))

    printf 'D %s U %s' "$(fmt "$rx")" "$(fmt "$tx")" > "$OUT.tmp"
    mv "$OUT.tmp" "$OUT"
done

#!/system/bin/sh
MODDIR=${0%/*}
INJECTOR="$MODDIR/common/inject_ie.sh"
LOG="/data/local/tmp/apple_hotspot_ie.log"

# Ждем полной загрузки системы
while [ "$(getprop sys.boot_completed)" != "1" ]; do
  sleep 2
done

# Основные пути, куда Android кладет конфиги hostapd
HOSTAPD_DIRS="/data/vendor/wifi/hostapd /data/misc/wifi"

echo "[$(date)] Service started" > "$LOG"

# Первый прогон на случай, если точка доступа уже поднята
sh "$INJECTOR"

if command -v inotifyd >/dev/null 2>&1; then
  for DIR in $HOSTAPD_DIRS; do
    if [ -d "$DIR" ]; then
      echo "[$(date)] Watching $DIR via inotifyd" >> "$LOG"
      inotifyd "$INJECTOR" "$DIR:wc" &
    fi
  done
  wait
else
  echo "[$(date)] inotifyd not found, falling back to polling" >> "$LOG"
  while true; do
    sh "$INJECTOR"
    sleep 3
  done
fi

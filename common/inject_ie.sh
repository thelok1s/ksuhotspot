#!/system/bin/sh
IE="DD0A0017F206010103010000"
LOG="/data/local/tmp/apple_hotspot_ie.log"
HOSTAPD_DIRS="/data/vendor/wifi/hostapd /data/misc/wifi"

for DIR in $HOSTAPD_DIRS; do
  [ -d "$DIR" ] || continue

  for CONF in "$DIR"/hostapd*.conf; do
    [ -f "$CONF" ] || continue

    # Пропускаем, если тег уже вставлен
    if grep -qi "vendor_elements=.*$IE" "$CONF"; then
      continue
    fi

    # Небольшая пауза, чтобы HAL успел дописать конфиг
    sleep 0.2

    if grep -qi "^vendor_elements=" "$CONF"; then
      # Дописываем к уже существующему vendor_elements без смены inode
      TMP="/data/local/tmp/hostapd_ie.tmp"
      sed "s/^\(vendor_elements=.*\)/\1$IE/i" "$CONF" > "$TMP"
      cat "$TMP" > "$CONF"
      rm -f "$TMP"
    else
      # Просто дописываем в конец файла
      printf "\nvendor_elements=%s\n" "$IE" >> "$CONF"
    fi

    echo "[$(date)] Injected IE into $CONF" >> "$LOG"

    # Пытаемся обновить Beacon на лету через hostapd_cli (без разрыва клиентов)
    IFACE=$(grep -m1 "^interface=" "$CONF" | cut -d= -f2)
    CTRL=$(grep -m1 "^ctrl_interface=" "$CONF" | cut -d= -f2)
    UPDATED=0

    if command -v hostapd_cli >/dev/null 2>&1 && [ -n "$IFACE" ] && [ -n "$CTRL" ] && [ -d "$CTRL" ]; then
      CURRENT_VE=$(grep -m1 "^vendor_elements=" "$CONF" | cut -d= -f2)
      if hostapd_cli -p "$CTRL" -i "$IFACE" set vendor_elements "$CURRENT_VE" >/dev/null 2>&1; then
        hostapd_cli -p "$CTRL" -i "$IFACE" update_beacon >/dev/null 2>&1
        echo "[$(date)] Updated beacon via hostapd_cli on $IFACE" >> "$LOG"
        UPDATED=1
      fi
    fi

    # Фолбэк: просим hostapd перечитать конфиг через SIGHUP
    if [ "$UPDATED" -eq 0 ]; then
      PID=$(pidof hostapd)
      if [ -n "$PID" ]; then
        kill -HUP $PID 2>/dev/null
        echo "[$(date)] Sent SIGHUP to hostapd (PID: $PID)" >> "$LOG"
      fi
    fi
  done
done

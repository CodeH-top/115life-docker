#!/usr/bin/with-contenv bash
set -e

/usr/local/bin/persist-machine-id.sh /config

mkdir -p /config/.config/openbox /config/.local/share/keyrings /config/.cache

if [ "${ENABLE_KIOSK:-true}" = "true" ] || [ "${ENABLE_KIOSK:-true}" = "1" ]; then
  cp -f /defaults/rc.xml /config/.config/openbox/rc.xml
  cp -f /defaults/menu.xml /config/.config/openbox/menu.xml
  cp -f /defaults/autostart /config/.config/openbox/autostart
fi

chown -R "${PUID:-1000}:${PGID:-1000}" /config/.config /config/.local /config/.cache /config/.machine-id 2>/dev/null || true

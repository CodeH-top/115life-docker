#!/bin/bash
# Persist /etc/machine-id inside /config so 115Life device fingerprint stays stable across container rebuilds
set -e

CONFIG_DIR="${1:-/config}"
MACHINE_ID_FILE="$CONFIG_DIR/.machine-id"

mkdir -p "$CONFIG_DIR" /var/lib/dbus

if [ ! -s "$MACHINE_ID_FILE" ]; then
  if command -v dbus-uuidgen >/dev/null 2>&1; then
    dbus-uuidgen > "$MACHINE_ID_FILE"
  else
    head -c 16 /dev/urandom | od -An -tx1 | tr -d ' \n' > "$MACHINE_ID_FILE"
    printf '\n' >> "$MACHINE_ID_FILE"
  fi
fi

cp -f "$MACHINE_ID_FILE" /etc/machine-id
cp -f "$MACHINE_ID_FILE" /var/lib/dbus/machine-id
chmod 644 /etc/machine-id /var/lib/dbus/machine-id

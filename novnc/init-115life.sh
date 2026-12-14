#!/bin/sh
set -e

/usr/local/bin/persist-machine-id.sh /config

mkdir -p /config/.config /config/.local/share/keyrings /config/.cache
chown -R "${USER_ID:-1000}:${GROUP_ID:-1000}" /config/.config /config/.local /config/.cache /config/.machine-id 2>/dev/null || true

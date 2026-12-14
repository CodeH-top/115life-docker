#!/bin/bash
set -u

export HOME="${HOME:-/config}"
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export LANG="${LANG:-zh_CN.UTF-8}"
export LC_ALL="${LC_ALL:-$LANG}"
export DOWNLOAD_DIR="${DOWNLOAD_DIR:-/download}"
export AUTO_RESTART_APP="${AUTO_RESTART_APP:-true}"
export APP_EXTRA_ARGS="${APP_EXTRA_ARGS:-}"

if [ -n "${UI_SCALE:-}" ]; then
  export AVALONIA_GLOBAL_SCALE_FACTOR="$UI_SCALE"
  export GDK_SCALE="${UI_SCALE%.*}"
fi

mkdir -p \
  "$XDG_CONFIG_HOME" \
  "$XDG_DATA_HOME/keyrings" \
  "$XDG_CACHE_HOME" \
  "$HOME/Desktop" \
  "$HOME/Downloads"

# Link ~/Downloads -> DOWNLOAD_DIR if DOWNLOAD_DIR exists and ~/Downloads is empty
if [ -d "$DOWNLOAD_DIR" ] && [ ! -L "$HOME/Downloads" ]; then
  if [ -z "$(ls -A "$HOME/Downloads" 2>/dev/null)" ]; then
    rmdir "$HOME/Downloads" 2>/dev/null || true
    ln -s "$DOWNLOAD_DIR" "$HOME/Downloads" 2>/dev/null || true
  fi
fi

# Start a session D-Bus if not already running
if [ -z "${DBUS_SESSION_BUS_ADDRESS:-}" ]; then
  eval "$(dbus-launch --sh-syntax)"
  export DBUS_SESSION_BUS_ADDRESS
  export DBUS_SESSION_BUS_PID
fi

# Initialize and unlock a persistent passwordless gnome-keyring for libsecret
# This prevents login session loss across container restarts/rebuilds
if command -v gnome-keyring-daemon >/dev/null 2>&1; then
  KEYRING_DIR="$XDG_DATA_HOME/keyrings"
  if [ ! -f "$KEYRING_DIR/default" ]; then
    printf 'login' > "$KEYRING_DIR/default"
  fi
  eval "$(printf '\n' | gnome-keyring-daemon --replace --daemonize --unlock --components=secrets 2>/dev/null || true)"
  export GNOME_KEYRING_CONTROL
fi

run_app() {
  # shellcheck disable=SC2086
  /opt/115life/Life115 $APP_EXTRA_ARGS
}

# Keep fixed-size login window centered even after dynamic browser/Selkies resize
center_small_windows() {
  command -v xdotool >/dev/null 2>&1 || return 0
  command -v xrandr >/dev/null 2>&1 || return 0
  while true; do
    sleep 1.5
    RES=$(xrandr 2>/dev/null | awk '/\*/{print $1; exit}')
    [ -n "$RES" ] || continue
    SW=${RES%x*}
    SH=${RES#*x}
    [ "$SW" -gt 200 ] 2>/dev/null || continue
    PID=$(pgrep -f /opt/115life/Life115 | head -n 1 || true)
    [ -n "$PID" ] || continue
    for wid in $(xdotool search --onlyvisible --pid "$PID" 2>/dev/null || true); do
      eval "$(xdotool getwindowgeometry --shell "$wid" 2>/dev/null || true)"
      if [ "${WIDTH:-0}" -gt 100 ] && [ "${WIDTH:-0}" -lt $((SW * 7 / 10)) ]; then
        NX=$(((SW - WIDTH) / 2))
        NY=$(((SH - HEIGHT) / 2))
        DX=$((${X:-0} - NX)); [ "$DX" -lt 0 ] && DX=$((-DX))
        DY=$((${Y:-0} - NY)); [ "$DY" -lt 0 ] && DY=$((-DY))
        if [ "$DX" -gt 20 ] || [ "$DY" -gt 20 ]; then
          xdotool windowmove "$wid" "$NX" "$NY" 2>/dev/null || true
        fi
      fi
    done
  done
}

center_small_windows &

if [ "$AUTO_RESTART_APP" = "true" ] || [ "$AUTO_RESTART_APP" = "1" ]; then
  while true; do
    run_app
    code=$?
    echo "[115life] Life115 exited with code $code, restarting in 2s..." >&2
    sleep 2
  done
else
  exec /opt/115life/Life115 $APP_EXTRA_ARGS
fi

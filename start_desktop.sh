#!/bin/bash
# 🛡️ Sentinel: Hardened Virtual Desktop Startup
set -euo pipefail

[[ "$(id -u)" -eq 0 ]] && { echo "Error: Do not run as root." >&2; exit 1; }

# Cleanup on exit to prevent orphaned processes and credential leakage
cleanup() {
    echo "Shutting down..."
    pkill -P $$ 2>/dev/null || true
    rm -f "${VNC_PW_FILE:-}"
}
trap cleanup EXIT INT TERM

# Setup restricted credentials
VNC_PW_FILE=$(mktemp)
chmod 600 "$VNC_PW_FILE"
VNC_PASS=$(openssl rand -base64 12)
printf "%s" "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PW_FILE"

# Start services with reduced attack surface
# -nolisten tcp (X11) and -localhost (VNC) prevent external network exposure
Xvfb :1 -screen 0 1280x800x24 -nolisten tcp >/dev/null 2>&1 &
sleep 2
DISPLAY=:1 fluxbox >/dev/null 2>&1 &
x11vnc -display :1 -rfbport 5900 -rfbauth "$VNC_PW_FILE" -localhost -forever -shared >/dev/null 2>&1 &
websockify --bind=127.0.0.1 6080 localhost:5900 >/dev/null 2>&1 &

echo "Desktop ready at 127.0.0.1:6080 (Password: $VNC_PASS)"
wait

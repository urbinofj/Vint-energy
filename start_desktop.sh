#!/bin/bash
# Hardened Virtual Desktop Startup
set -euo pipefail
umask 077

# 1. Security Checks
[ "$(id -u)" -eq 0 ] && { echo "Do not run as root." >&2; exit 1; }
for cmd in Xvfb fluxbox x11vnc websockify openssl xauth mcookie; do
    command -v "$cmd" >/dev/null || { echo "$cmd missing." >&2; exit 1; }
done

# 2. Secure Credentials
SECURE_DIR=$(mktemp -d /tmp/desktop.XXXXXXXX)
export XAUTHORITY="$SECURE_DIR/.Xauthority"
printf "add :1 . %s\n" "$(mcookie)" | xauth -q >/dev/null 2>&1
VNC_PASSWD="$SECURE_DIR/passwd"
VNC_PASS=$(openssl rand -base64 12)
printf "%s" "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PASSWD" >/dev/null 2>&1

cleanup() {
    pkill -P $$ || true; rm -rf "$SECURE_DIR"
    [ -O /tmp/.X1-lock ] && rm -f /tmp/.X1-lock
    [ -O /tmp/.X11-unix/X1 ] && rm -f /tmp/.X11-unix/X1
}
trap cleanup EXIT INT TERM QUIT

# 3. Cleanup existing locks owned by us
[ -O /tmp/.X1-lock ] && rm -f /tmp/.X1-lock
[ -O /tmp/.X11-unix/X1 ] && rm -f /tmp/.X11-unix/X1

# 4. Start Services (Hardened)
echo "Starting Xvfb (Display :1, No TCP, Auth)..."
Xvfb :1 -screen 0 1280x800x24 -nolisten tcp -auth "$XAUTHORITY" >/dev/null 2>&1 &
XVFB_PID=$!

sleep 2
DISPLAY=:1 fluxbox >/dev/null 2>&1 &

echo "----------------------------------------"
echo "VNC Password: $VNC_PASS"
echo "----------------------------------------"
x11vnc -display :1 -rfbport 5900 -localhost -rfbauth "$VNC_PASSWD" -forever -shared >/dev/null 2>&1 &
websockify 127.0.0.1:6080 localhost:5900 >/dev/null 2>&1 &

echo "Desktop ready on localhost:6080 (VNC Bridge)"
wait $XVFB_PID

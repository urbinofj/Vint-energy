#!/bin/bash
# Secure Virtual Desktop Startup
set -euo pipefail

# Prevent running as root
if [ "$(id -u)" -eq 0 ]; then
    echo "Error: Do not run as root." >&2
    exit 1
fi

# Cleanup existing sessions for this user on Display :1
pkill -u "$(id -u)" -f "Xvfb :1" || true
pkill -u "$(id -u)" -f "x11vnc.*:1" || true

# Setup secure credentials
VNC_PASSWD_FILE=$(mktemp /tmp/vnc_p.$(id -u).XXXXXX)
chmod 600 "$VNC_PASSWD_FILE"

# Automated cleanup of sensitive credentials on script exit
trap 'rm -f "$VNC_PASSWD_FILE"' EXIT INT TERM

VNC_PASS=$(openssl rand -base64 12)
printf "%s" "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PASSWD_FILE"

# Start Services
Xvfb :1 -screen 0 1280x800x24 >/dev/null 2>&1 &
XVFB_PID=$!

sleep 2
DISPLAY=:1 fluxbox >/dev/null 2>&1 &

# VNC Password is shown only to the user
echo "VNC Password: $VNC_PASS"
x11vnc -display :1 -rfbport 5900 -rfbauth "$VNC_PASSWD_FILE" -localhost -forever -shared >/dev/null 2>&1 &

# Bind websockify to localhost
websockify --bind=127.0.0.1 6080 localhost:5900 >/dev/null 2>&1 &
DISPLAY=:1 xterm -geometry 80x24+10+10 &

echo "Desktop ready on 127.0.0.1:6080"
echo "To stop and cleanup, press Ctrl+C or kill this process ($$)."

# Wait for Xvfb to keep the script and the password file alive
wait $XVFB_PID

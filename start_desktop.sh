#!/bin/bash
# Secure Virtual Desktop Startup
set -e

# 1. Dependency check
for cmd in Xvfb fluxbox x11vnc websockify openssl; do
    command -v $cmd >/dev/null || { echo "Error: $cmd missing"; exit 1; }
done

# 2. Cleanup existing sessions and old credentials
pkill -u "$(id -u)" -f "Xvfb|fluxbox|x11vnc|websockify" || true
# Try to clean up locks without sudo; will fail gracefully if owned by root
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true
rm -f /tmp/vnc_p.$(id -u).* 2>/dev/null || true

# 3. Setup secure credentials
VNC_PASSWD_FILE=$(mktemp /tmp/vnc_p.$(id -u).XXXXXX)
chmod 600 "$VNC_PASSWD_FILE"
VNC_PASS=$(openssl rand -base64 12)
echo "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PASSWD_FILE"

# 4. Start Services
Xvfb :1 -screen 0 1280x800x24 >/dev/null 2>&1 &
sleep 2
DISPLAY=:1 fluxbox >/dev/null 2>&1 &
sleep 2

echo "VNC Password: $VNC_PASS (Restricted to localhost)"
x11vnc -display :1 -rfbport 5900 -rfbauth "$VNC_PASSWD_FILE" -localhost -forever -shared >/dev/null 2>&1 &
sleep 2

# Bind websockify to localhost for maximum security
websockify --bind=127.0.0.1 6080 localhost:5900 >/dev/null 2>&1 &
DISPLAY=:1 xterm -geometry 80x24+10+10 &
echo "Desktop ready on :1. NoVNC on 127.0.0.1:6080"
echo "Note: Password file $VNC_PASSWD_FILE will be cleaned up on next run."

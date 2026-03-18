#!/bin/bash
# Secure Virtual Desktop Startup
set -euo pipefail

# Prevent running as root
if [ "$(id -u)" -eq 0 ]; then
    echo "Error: Do not run as root. Please run as a regular user." >&2
    exit 1
fi

# 1. Dependency Check
for cmd in Xvfb fluxbox x11vnc websockify openssl xauth mcookie; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "Error: $cmd is not installed. Please install it first." >&2
        exit 1
    fi
done

# Function to cleanup background processes on exit
cleanup() {
    echo "Shutting down..."
    # Kill all child processes of this script
    pkill -P $$ || true
    # Remove the secure temporary directory
    if [[ -n "${SECURE_TMP_DIR:-}" ]]; then
        rm -rf "$SECURE_TMP_DIR"
    fi
}
trap cleanup EXIT INT TERM

# Cleanup existing sessions for this user on Display :1
echo "Cleaning up stale sessions..."
pkill -u "$(id -u)" -f "Xvfb :1" || true
pkill -u "$(id -u)" -f "x11vnc.*:1" || true
# Try to remove stale lock files if they belong to us or we have sudo
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true

# Setup secure credentials in a private temporary directory
SECURE_TMP_DIR=$(mktemp -d /tmp/desktop.$(id -u).XXXXXX)
chmod 700 "$SECURE_TMP_DIR"

VNC_PASSWD_FILE="$SECURE_TMP_DIR/vnc_passwd"
VNC_SOCKET="$SECURE_TMP_DIR/vnc_socket"
export XAUTHORITY="$SECURE_TMP_DIR/Xauthority"

# Generate a strong random password
VNC_PASS=$(openssl rand -base64 12)

# Securely store password without exposing it in process list
printf "%s" "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PASSWD_FILE" >/dev/null 2>&1

# Initialize X11 cookie authentication
echo "Initializing X11 MIT-MAGIC-COOKIE-1 authentication..."
MCOOKIE=$(mcookie)
xauth -f "$XAUTHORITY" add :1 . "$MCOOKIE" >/dev/null 2>&1

# Start Services
echo "Starting Xvfb on :1 (hardened with -nolisten tcp and -auth)..."
# -nolisten tcp prevents X11 from listening on network ports
# -auth enforces cookie authentication
Xvfb :1 -screen 0 1280x800x24 -nolisten tcp -auth "$XAUTHORITY" >/dev/null 2>&1 &
XVFB_PID=$!

# Wait for X server to be ready
sleep 2

echo "Starting Window Manager (fluxbox)..."
DISPLAY=:1 fluxbox >/dev/null 2>&1 &

# VNC Password is shown only to the user's terminal
echo "----------------------------------------"
echo "VNC Password: $VNC_PASS"
echo "----------------------------------------"

echo "Starting x11vnc on private Unix socket..."
# -unixsock enables communication over a Unix Domain Socket
# -rfbport 0 disables the TCP listener
# -rfbport 0 should disable the TCP listener
# -listen localhost and -listenv6 ::1 restrict any remaining TCP listener to loopback
# -rfbauth uses the secure password file
x11vnc -display :1 -rfbport 0 -listen localhost -listenv6 ::1 -localhost -unixsock "$VNC_SOCKET" -unixshm -rfbauth "$VNC_PASSWD_FILE" -forever -shared >/dev/null 2>&1 &

# Bind websockify to localhost only, connecting to the x11vnc Unix socket
echo "Starting Websockify on 127.0.0.1:6080..."
websockify 127.0.0.1:6080 --unix-target="$VNC_SOCKET" >/dev/null 2>&1 &

echo "Starting initial terminal (xterm)..."
DISPLAY=:1 xterm -geometry 80x24+10+10 &

echo "Desktop ready on http://127.0.0.1:6080"
echo "To stop and cleanup, press Ctrl+C or kill this process ($$)."

# Wait for Xvfb to keep the script and its cleanup trap active
wait $XVFB_PID

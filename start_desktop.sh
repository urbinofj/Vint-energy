#!/bin/bash
# Secure Virtual Desktop Startup
set -euo pipefail

# 1. Hardening Environment
# Restrict file creation permissions to the current user only
umask 077
# Disable core dumps to prevent sensitive data leakage on crash
ulimit -c 0

# Prevent running as root
if [ "$(id -u)" -eq 0 ]; then
    echo "Error: Do not run as root. Please run as a regular user." >&2
    exit 1
fi

# 1. Dependency Check
for cmd in Xvfb fluxbox x11vnc websockify openssl xauth mcookie xterm; do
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
    # Cleanup X11 sockets/locks if they belong to us
    if [ -O /tmp/.X11-unix/X1 ]; then
        rm -f /tmp/.X11-unix/X1
    fi
    if [ -O /tmp/.X1-lock ]; then
        rm -f /tmp/.X1-lock
    fi
}
trap cleanup EXIT INT TERM QUIT

# Cleanup existing sessions for this user on Display :1
echo "Cleaning up stale sessions..."
pkill -u "$(id -u)" -f "Xvfb :1" || true
pkill -u "$(id -u)" -f "x11vnc.*:1" || true
# Try to remove stale lock files if they belong to us or we have sudo
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1 2>/dev/null || true

# Setup secure credentials in a private temporary directory
SECURE_TMP_DIR=$(mktemp -d /tmp/desktop.$(id -u).XXXXXX)
readonly SECURE_TMP_DIR
chmod 700 "$SECURE_TMP_DIR"

readonly VNC_PASSWD_FILE="$SECURE_TMP_DIR/vnc_passwd"
readonly VNC_SOCKET="$SECURE_TMP_DIR/vnc_socket"
export XAUTHORITY="$SECURE_TMP_DIR/Xauthority"
readonly XAUTHORITY

# Generate a strong random password
VNC_PASS=$(openssl rand -base64 12)
readonly VNC_PASS

# Securely store password without exposing it in process list
printf "%s" "$VNC_PASS" | x11vnc -storepasswd - "$VNC_PASSWD_FILE" >/dev/null 2>&1

# Initialize X11 cookie authentication
echo "Initializing X11 MIT-MAGIC-COOKIE-1 authentication..."
MCOOKIE=$(mcookie)
readonly MCOOKIE
# Pass the cookie to xauth via stdin to prevent leakage in the process list
printf "add :1 . %s\n" "$MCOOKIE" | xauth -f "$XAUTHORITY" >/dev/null 2>&1

# Start Services
echo "Starting Xvfb on :1 (hardened with -nolisten tcp, -auth, and disabled extensions)..."
# -nolisten tcp prevents X11 from listening on network ports
# -auth enforces cookie authentication
# -extension <name> disables the specified X11 extension to reduce attack surface
Xvfb :1 -screen 0 1280x800x24 -nolisten tcp -auth "$XAUTHORITY" -extension RECORD -extension XINERAMA -extension XVideo >/dev/null 2>&1 &
XVFB_PID=$!

# Wait for X server to be ready and verify socket ownership
for i in {1..20}; do
    # Check if a socket exists on :1
    if [ -S /tmp/.X11-unix/X1 ]; then
        # Ensure we own the socket to prevent connection hijacking
        if [ ! -O /tmp/.X11-unix/X1 ]; then
            echo "Error: X11 socket /tmp/.X11-unix/X1 exists but is not owned by us!" >&2
            exit 1
        fi
        # Also check for lock file ownership if it exists
        if [ -f /tmp/.X1-lock ] && [ ! -O /tmp/.X1-lock ]; then
            echo "Error: X11 lock file /tmp/.X1-lock exists but is not owned by us!" >&2
            exit 1
        fi
        break
    fi
    # If Xvfb failed to start (e.g., port already in use by another user), it might exit early
    if ! kill -0 "$XVFB_PID" 2>/dev/null; then
        echo "Error: Xvfb failed to start (check if display :1 is already in use by another user)." >&2
        exit 1
    fi
    sleep 0.5
    if [ $i -eq 20 ]; then
        echo "Error: Xvfb failed to start within timeout." >&2
        exit 1
    fi
done

echo "Starting Window Manager (fluxbox)..."
DISPLAY=:1 fluxbox >/dev/null 2>&1 &
FLUXBOX_PID=$!

# VNC Password is shown only to the user's terminal if stdout is a TTY
if [ -t 1 ]; then
    echo "----------------------------------------"
    printf "VNC Password: %s\n" "$VNC_PASS"
    echo "----------------------------------------"
else
    echo "VNC password generated (Secure TTY required for display)."
fi

echo "Starting x11vnc on private Unix socket..."
# -unixsock enables communication over a Unix Domain Socket
# -rfbport 0 disables the TCP listener
# -listen localhost and -listenv6 ::1 restrict any remaining TCP listener to loopback
# -rfbauth uses the secure password file
x11vnc -display :1 -rfbport 0 -listen localhost -listenv6 ::1 -localhost -unixsock "$VNC_SOCKET" -unixshm -rfbauth "$VNC_PASSWD_FILE" -forever -shared >/dev/null 2>&1 &
X11VNC_PID=$!

# Wait for x11vnc socket
for i in {1..10}; do
    if [ -S "$VNC_SOCKET" ]; then break; fi
    sleep 0.5
done

# Bind websockify to localhost only, connecting to the x11vnc Unix socket
echo "Starting Websockify on 127.0.0.1:6080..."
websockify 127.0.0.1:6080 --unix-target="$VNC_SOCKET" >/dev/null 2>&1 &
WEBSOCKIFY_PID=$!

# Verify background processes are running
sleep 1
for pid in "$XVFB_PID" "$FLUXBOX_PID" "$X11VNC_PID" "$WEBSOCKIFY_PID"; do
    if ! kill -0 "$pid" 2>/dev/null; then
        echo "Error: Critical service (PID $pid) failed to start." >&2
        exit 1
    fi
done

echo "Starting initial terminal (xterm)..."
DISPLAY=:1 xterm -geometry 80x24+10+10 &

echo "Desktop ready on http://127.0.0.1:6080"
echo "To stop and cleanup, press Ctrl+C or kill this process ($$)."

# Wait for Xvfb to keep the script and its cleanup trap active
wait $XVFB_PID

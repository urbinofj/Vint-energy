#!/bin/bash
# Start Virtual Desktop Script - Refined

# 1. Dependency Check
for cmd in Xvfb fluxbox x11vnc websockify; do
    if ! command -v $cmd &> /dev/null; then
        echo "Error: $cmd is not installed. Please install it first."
        exit 1
    fi
done

# 2. Cleanup existing processes and locks
echo "Cleaning up existing processes and locks..."
pkill -f Xvfb
pkill -f fluxbox
pkill -f x11vnc
pkill -f websockify
sleep 1

sudo rm -f /tmp/.X1-lock
sudo rm -rf /tmp/.X11-unix/X1

# 3. Start Xvfb
echo "Starting Xvfb on :1..."
Xvfb :1 -screen 0 1280x800x24 > /tmp/xvfb.log 2>&1 &
sleep 2

# 4. Start Window Manager
echo "Starting Fluxbox..."
DISPLAY=:1 fluxbox > /tmp/fluxbox.log 2>&1 &
sleep 2

# 5. Start VNC Server on port 5900
echo "Starting x11vnc on port 5900..."
x11vnc -display :1 -rfbport 5900 -nopw -forever -shared > /tmp/x11vnc.log 2>&1 &
sleep 2

# 6. Start Websockify bridge for NoVNC on port 6080
echo "Starting Websockify on port 6080..."
websockify 6080 localhost:5900 > /tmp/websockify.log 2>&1 &
sleep 2

# 7. Start an initial terminal
echo "Starting xterm..."
DISPLAY=:1 xterm -geometry 80x24+10+10 &

echo "Desktop started successfully on :1"
echo "VNC: localhost:5900"
echo "NoVNC Bridge: localhost:6080"

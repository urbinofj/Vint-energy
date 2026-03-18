## 2025-03-17 - [Add X11 Cookie Authentication]
**Vulnerability:** X11 server was accessible to any local user without authentication. While `-nolisten tcp` restricted network access, local users could still connect to the X server, potentially sniffing keys or injecting commands if a session was active.
**Learning:** Default Xvfb/X11 configurations often lack local authentication. Using MIT-MAGIC-COOKIE-1 provides a simple but effective defense-in-depth layer for shared environments.
**Prevention:** Always use `-auth` with a randomly generated cookie stored in a private (mode 700) directory for virtual desktop environments.

## 2025-03-18 - [Use Unix Domain Sockets for VNC]
**Vulnerability:** Even when restricted to `localhost`, VNC servers typically listen on TCP ports (e.g., 5900). This exposes an internal communication channel to all local users.
**Learning:** Transitioning to Unix Domain Sockets for internal bridges between `x11vnc` and `websockify` removes the need for local TCP listeners entirely.
**Prevention:** Use `-unixsock` and `-rfbport 0` in `x11vnc` to bridge to `websockify` via a private socket file. Always verify that no unintended TCP listeners remain.

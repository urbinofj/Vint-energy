## 2026-03-26 - [Harden Virtual Desktop Startup]
**Vulnerability:** Default virtual desktop scripts often run as root, lack VNC authentication, and expose services (X11, VNC) to the network, increasing the attack surface for privilege escalation and unauthorized access.
**Learning:** Combining non-root execution checks, `umask 077` for credential isolation, and binding all services to `localhost`/`127.0.0.1` creates a robust, secure-by-default environment for GUI applications.
**Prevention:** Always enforce non-root execution, generate dynamic session-based passwords for VNC, and use `-nolisten tcp` for X servers to ensure isolation in shared environments.

## 2026-03-26 - [X11 Authentication Hardening]
**Vulnerability:** X11 servers (like Xvfb) started without authentication allow any local user to connect to the display, enabling unauthorized screen monitoring and input injection.
**Learning:** Using `mcookie` and `xauth` to generate and enforce MIT-MAGIC-COOKIE-1 authentication restricts X11 access to authorized users possessing a private cookie file.
**Prevention:** Always use the `-auth` flag with Xvfb and manage the `.Xauthority` file in a secure directory with 700 permissions.

## 2026-03-28 - [VNC-over-Websocket Hardening]
**Vulnerability:** Simple VNC-to-Websocket bridges often expose internal VNC ports to the network or use weak authentication, risking unauthorized access to the graphical environment.
**Learning:** Restricting both VNC (`-localhost -listen localhost`) and Websockify (`127.0.0.1:6080`) to the loopback interface, combined with per-session password generation, significantly reduces the local and network attack surface.
**Prevention:** Always bind internal bridges to loopback and use dynamic, session-specific credentials for all components of the graphical stack.

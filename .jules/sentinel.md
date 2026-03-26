## 2026-03-26 - [Harden Virtual Desktop Startup]
**Vulnerability:** Default virtual desktop scripts often run as root, lack VNC authentication, and expose services (X11, VNC) to the network, increasing the attack surface for privilege escalation and unauthorized access.
**Learning:** Combining non-root execution checks, `umask 077` for credential isolation, and binding all services to `localhost`/`127.0.0.1` creates a robust, secure-by-default environment for GUI applications.
**Prevention:** Always enforce non-root execution, generate dynamic session-based passwords for VNC, and use `-nolisten tcp` for X servers to ensure isolation in shared environments.

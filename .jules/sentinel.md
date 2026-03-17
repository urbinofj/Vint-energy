## 2025-03-17 - [Add X11 Cookie Authentication]
**Vulnerability:** X11 server was accessible to any local user without authentication. While `-nolisten tcp` restricted network access, local users could still connect to the X server, potentially sniffing keys or injecting commands if a session was active.
**Learning:** Default Xvfb/X11 configurations often lack local authentication. Using MIT-MAGIC-COOKIE-1 provides a simple but effective defense-in-depth layer for shared environments.
**Prevention:** Always use `-auth` with a randomly generated cookie stored in a private (mode 700) directory for virtual desktop environments.

## 2025-03-17 - [Add X11 Cookie Authentication]
**Vulnerability:** X11 server was accessible to any local user without authentication. While `-nolisten tcp` restricted network access, local users could still connect to the X server, potentially sniffing keys or injecting commands if a session was active.
**Learning:** Default Xvfb/X11 configurations often lack local authentication. Using MIT-MAGIC-COOKIE-1 provides a simple but effective defense-in-depth layer for shared environments.
**Prevention:** Always use `-auth` with a randomly generated cookie stored in a private (mode 700) directory for virtual desktop environments.

## 2025-03-18 - [Use Unix Domain Sockets for VNC]
**Vulnerability:** Even when restricted to `localhost`, VNC servers typically listen on TCP ports (e.g., 5900). This exposes an internal communication channel to all local users.
**Learning:** Transitioning to Unix Domain Sockets for internal bridges between `x11vnc` and `websockify` removes the need for local TCP listeners entirely.
**Prevention:** Use `-unixsock` and `-rfbport 0` in `x11vnc` to bridge to `websockify` via a private socket file. Always verify that no unintended TCP listeners remain.

## 2025-03-19 - [Enforce X11 Socket Ownership and umask Hardening]
**Vulnerability:** Even with local authentication, if an attacker creates a root-owned X11 socket or lock file before the user starts their desktop, they could prevent the user from starting a secure session or trick them into connecting to a compromised server. Additionally, default umask might create sensitive files (like logs or credential files) with overly permissive permissions.
**Learning:** Hardening the script environment with `umask 077` and `ulimit -c 0` provides baseline security for all files and processes. Explicitly verifying ownership of `/tmp/.X11-unix/X1` and `/tmp/.X1-lock` ensures the user is connecting to THEIR X server, not one pre-created by another user.
**Prevention:** Set `umask 077` at the script's entry point and implement ownership checks for any shared resource (like /tmp sockets) before usage.

## 2026-03-21 - [Avoid Secret Leakage in Process List]
**Vulnerability:** Passing secrets (like X11 cookies or passwords) as command-line arguments (e.g., `xauth add :1 . $COOKIE`) makes them briefly visible to all local users via the process list (e.g., `ps aux`).
**Learning:** Many security tools support reading sensitive data from standard input or files. Transitioning to `printf ... | tool` prevents this leakage.
**Prevention:** Never pass secrets as command-line arguments. Use stdin or restricted temporary files to deliver sensitive credentials to background processes.

## 2026-03-22 - [Harden Virtual Desktop Process Management and Cleanup]
**Vulnerability:** Incomplete health checks might allow the script to continue running even if a critical service (like the window manager or VNC bridge) failed. Additionally, failing to explicitly cleanup X11 lock files and sockets on script termination could lead to minor denial-of-service for the user in subsequent sessions.
**Learning:** Monitoring all background PIDs and implementing explicit ownership-aware cleanup of shared resources (like /tmp sockets) ensures a robust and reliable session lifecycle. Marking sensitive configuration variables as `readonly` adds another layer of defense against accidental or malicious modification.
**Prevention:** Always capture PIDs of background services and verify them during initialization. Implement comprehensive `trap` handlers that cleanup both processes and temporary filesystem resources. Use `readonly` for sensitive shell variables.

## 2026-04-02 - [Prevent Secret Leakage in Non-Interactive Logs]
**Vulnerability:** Automatically printing dynamic passwords (like VNC session keys) to stdout can lead to their accidental inclusion in persistent build logs or system journals if the script is run by an automated agent.
**Learning:** Checking for a TTY (`[ -t 1 ]`) before printing sensitive information ensures that secrets are only displayed when a human user is likely present to receive them.
**Prevention:** Implement TTY checks for all terminal-based secret displays. Provide generic fallback messages for non-interactive environments to maintain visibility without risking leakage.

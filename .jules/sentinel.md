## 2025-03-13 - [Security Enhancement] VNC Password Protection and Secure Temp Files
**Vulnerability:** The VNC server was starting without password protection and without restriction to localhost. Additionally, temporary files were stored using hardcoded paths in `/tmp`, making them vulnerable to symlink attacks.
**Learning:** Default configurations often prioritize convenience over security. Hardcoded `/tmp` paths for sensitive data (like VNC password files) can be exploited on multi-user systems. Passing secrets as command-line arguments can expose them in the process list.
**Prevention:**
1. Enforce VNC password protection and restrict access to `localhost` when possible.
2. Use `mktemp` with user-specific prefixes to create temporary files securely.
3. Apply restrictive permissions (`chmod 600`) to sensitive temporary files and ensure they are cleaned up in the next run.
4. Use `stdin` to pass passwords to commands instead of command-line arguments to avoid exposure in the process tree.
5. Use `pkill -u "$(id -u)"` to ensure processes are only killed for the current user.
6. Bind both the VNC server and the WebSocket bridge (e.g., websockify) to `localhost` to minimize network exposure.

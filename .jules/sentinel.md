## 2026-04-07 - [Foundational Repository Hardening]
**Vulnerability:** A repository without a robust secret scanner and a security-focused `.gitignore` is highly susceptible to accidental credential leakage. Furthermore, world-writable files in shared environments can lead to local privilege escalation or data tampering.
**Learning:** Hardening the repository's foundational configuration with explicit detective (security-check.sh) and preventive (.gitignore) controls provides a baseline for all subsequent development.
**Prevention:** Implement a standard security scanner that checks for both secrets (using robust regex with `--` to prevent option injection) and insecure file permissions. Maintain a comprehensive `.gitignore` that anticipates common security artifacts (VNC, X11, SSH keys).

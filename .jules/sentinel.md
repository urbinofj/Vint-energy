# Sentinel Security Journal - Critical Learnings

## 2024-04-11 - Foundational Security Hardening
**Vulnerability:** Initial repository state lacked standard security controls, risking accidental exposure of secrets and environment artifacts (VNC/X11).
**Learning:** Establishing a secure baseline with .gitignore and automated secret scanning is a critical first step for any new project to prevent common security pitfalls.
**Prevention:** Always initialize new repositories with a comprehensive .gitignore and a lightweight secret scanner.

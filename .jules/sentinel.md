# Sentinel Security Journal - Critical Learnings

## 2024-04-12 - Hardening Against VNC/X11 Artifact Exposure
**Vulnerability:** The repository's use of virtual desktops (Xvfb/x11vnc) creates transient sensitive artifacts like `Xauthority` and `vnc_passwd` which are not blocked by default.
**Learning:** In projects involving remote desktop or automation environments, default .gitignore files often miss environment-specific secrets that can leak sensitive session information.
**Prevention:** Explicitly block X11 lock files, VNC sockets, and authentication cookies in the foundational .gitignore.

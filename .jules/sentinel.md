## 2026-04-24 - [Foundational Security Baseline]
**Vulnerability:** In sparse repositories, the lack of foundational security controls like a `.gitignore` poses a significant risk of accidental exposure of sensitive credentials (.env, VNC passwords) and session artifacts (.Xauthority).
**Learning:** Establishing a security baseline early is critical to prevent leaks, especially in environments where developers may introduce scripts with hardcoded or transient secrets.
**Prevention:** Implement a robust `.gitignore` covering universal secret patterns and environment-specific artifacts, and maintain a security journal to track critical learnings.

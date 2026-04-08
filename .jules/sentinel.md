# Sentinel Security Journal - Critical Learnings

## 2024-04-08 - Foundational Security Hardening
**Vulnerability:** Lack of basic security infrastructure in a sparse repository, making it prone to accidental secret leakage and insecure environment setup.
**Learning:** In projects with non-standard stacks (like X11/VNC for TikTok automation), a robust .gitignore and a local security scanner are essential first steps to prevent credential commits and local privilege escalation.
**Prevention:** Always implement a baseline .gitignore covering both common (.env) and environment-specific (VNC/X11) artifacts, alongside an automated secret scanner.

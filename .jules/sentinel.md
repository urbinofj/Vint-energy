## 2025-05-15 - [Foundational Security via .gitignore and Scanning]
**Vulnerability:** Accidental commitment of secrets or sensitive artifacts (e.g., .env, VNC passwords, private keys).
**Learning:** A robust .gitignore is the first line of defense, but must be paired with local scanning (security-check.sh) to catch patterns like hardcoded API keys before they are committed.
**Prevention:** Always maintain a security-focused .gitignore and integrate an automated secret scanner into the development workflow.

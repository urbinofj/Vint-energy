## 2024-05-15 - [Initial Security Hardening: Secret Exclusion]
**Vulnerability:** Lack of a comprehensive `.gitignore` in a repository can lead to the accidental commitment of sensitive files like `.env`, SSH keys, and cloud credentials.
**Learning:** Foundational security starts with prevention at the source. Implementing a robust `.gitignore` tailored for common environment and credential artifacts is a high-impact, low-maintenance security baseline.
**Prevention:** Always include a security-focused `.gitignore` that blocks common secret containers (like `.env`) and system artifacts that might contain sensitive runtime state.

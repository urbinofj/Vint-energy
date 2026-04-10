# Sentinel Security Journal - Critical Learnings

## 2026-04-10 - Foundational Security Hardening
**Vulnerability:** Initial repository state lacked standard security controls, risking accidental exposure of secrets and environment artifacts.
**Learning:** Establishing a secure baseline with `.gitignore` and a specialized security scanner is a critical first step for any new project to prevent common security pitfalls.
**Prevention:** Always initialize new repositories with a comprehensive `.gitignore` and automated secret scanning scripts.

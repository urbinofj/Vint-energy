## 2026-03-25 - [Secret Protection via .gitignore and Scanning]
**Vulnerability:** Accidental commitment of sensitive artifacts (API keys, passwords, local config files) can lead to critical security breaches. This is common in projects without a robust exclusion policy or automated checks.
**Learning:** Defense in depth requires both preventive measures (like .gitignore) and detective controls (like a secret scanner). Automating these checks early in the development lifecycle prevents high-impact vulnerabilities before they are merged.
**Prevention:** Always maintain a project-specific .gitignore covering sensitive credentials. Use automated scripts or tools (e.g., security-check.sh or gitleaks) to scan for hardcoded secrets before every commit.

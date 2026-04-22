# Sentinel Security Journal - Critical Learnings

## 2026-04-22 - Establishing Foundational Security Baseline
**Vulnerability:** Lack of foundational security controls (e.g., `.gitignore`, automated secret scanning) poses a risk of accidental exposure of sensitive credentials and environment-specific artifacts.
**Learning:** In sparse repositories, explicitly defining a security baseline is a critical first step to prevent common vulnerabilities like secret leakage and session artifact exposure.
**Prevention:** Implement a comprehensive `.gitignore` targeting environment secrets (X11/VNC) and integrate automated scanning (Gitleaks) to protect the entire commit history.

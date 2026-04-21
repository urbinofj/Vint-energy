# Sentinel Security Journal

## 2026-04-21 - Foundational Security Baseline
**Vulnerability:** Risk of accidental leakage of secrets (.env, keys) and environment artifacts (VNC/X11) due to missing .gitignore in a sparse repository.
**Learning:** In initial repository setups or sparse environments, the absence of basic safety nets like .gitignore increases the likelihood of human error leading to credential exposure.
**Prevention:** Implement a standard, security-focused .gitignore early in the project lifecycle to enforce the "Secure by Default" principle.

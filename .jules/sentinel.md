## 2026-05-20 - [Security Improvement] Foundational Security Baseline
**Vulnerability:** The repository lacked a security baseline, including a .gitignore for secrets, a SECURITY.md policy, and automated secret scanning.
**Learning:** Establishing a baseline early prevents accidental credential leakage and provides a clear path for vulnerability reporting.
**Prevention:**
1. Use a robust .gitignore to exclude secrets and transient artifacts.
2. Implement automated secret scanning (Gitleaks) in CI/CD.
3. Provide a SECURITY.md for responsible disclosure.

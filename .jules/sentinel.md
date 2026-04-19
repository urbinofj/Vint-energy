## 2026-04-19 - [Security Enhancement] Foundational Security Baseline
**Vulnerability:** The repository lacked basic security controls like a `.gitignore` for secrets and automated secret scanning, increasing the risk of accidental credential exposure.
**Learning:** Establishing a security baseline early, especially in sparse repositories, prevents high-impact vulnerabilities like secret leakage before they occur.
**Prevention:**
1. Maintain a comprehensive `.gitignore` for all sensitive file patterns.
2. Integrate automated secret detection (e.g., Gitleaks) into CI/CD pipelines.

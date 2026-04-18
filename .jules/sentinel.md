## 2026-04-18 - [Foundational Security Baseline]
**Vulnerability:** Lack of foundational security controls (no .gitignore for secrets/artifacts, no automated secret scanner).
**Learning:** Initial project state lacked basic protection against accidental secret exposure and artifact leakage. Establishing a secure baseline early is critical for defense-in-depth in sparse repositories.
**Prevention:** Implement comprehensive .gitignore patterns and integrate automated tools like Gitleaks into the CI/CD pipeline to catch secrets before they are committed.

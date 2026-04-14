## 2026-04-14 - [Industrial-Grade Secret Protection]
**Vulnerability:** Custom, primitive secret scanners (like grep wrappers) are unreliable and hard to maintain, often leading to false sense of security or high noise.
**Learning:** Prefer established industry tools (like Gitleaks) integrated into CI/CD for robust secret detection. Avoid polluting repositories with environment-specific exclusion rules.
**Prevention:** Use professional security actions in workflows and maintain a clean, focused .gitignore.

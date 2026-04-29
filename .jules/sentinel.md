## 2026-04-29 - [Foundational Security Baseline]
**Vulnerability:** Lack of foundational security controls (e.g., `.gitignore`, automated secret scanning) poses a risk of accidental exposure of sensitive credentials and environment-specific artifacts in sparse or newly initialized repositories.
**Learning:** Establishing a baseline security posture early in the project lifecycle prevents technical debt and reduces the likelihood of critical leaks that are difficult to scrub from git history.
**Prevention:** Always implement a robust `.gitignore` covering common secrets and environment artifacts, and integrate automated secret scanning (like Gitleaks) as a first-order task.

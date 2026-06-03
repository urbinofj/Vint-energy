## 2026-06-03 - [Security Enhancement] Foundational Security Baseline
**Vulnerability:** The repository lacked a formal security policy, automated secret scanning, and standardized exclusion of virtual desktop artifacts, increasing the risk of accidental exposure and uncoordinated vulnerability reports.
**Learning:** In sparse or operational repositories, the absence of a baseline is a primary risk factor as it defaults to "fail-open" for secrets and "undefined" for reporting.
**Prevention:**
1. Maintain a robust `.gitignore` specifically covering VNC/X11 artifacts.
2. Implement automated secret scanning (e.g., Gitleaks) as a hard gate.
3. Explicitly define a security policy in `SECURITY.md`.

## 2026-05-13 - Foundational Security Baseline
**Vulnerability:** Absence of basic security guardrails (.gitignore, SECURITY.md, secret scanning) in the repository.
**Learning:** Initial repository setup often lacks foundational security files, increasing the risk of accidental secret exposure.
**Prevention:** Establish a standardized security baseline early in the project lifecycle.

## 2026-05-13 - Gitleaks Action Requirement
**Vulnerability:** CI failure in automated secret scanning.
**Learning:** `gitleaks/gitleaks-action@v2` requires the `GITHUB_TOKEN` environment variable to successfully scan pull requests.
**Prevention:** Always include `GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}` in the `env` block of the Gitleaks action step.

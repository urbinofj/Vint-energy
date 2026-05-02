# Sentinel Security Journal - Critical Learnings

## 2026-05-02 - [Foundational Security Baseline]
**Vulnerability:** Lack of foundational security controls (no .gitignore for secrets/artifacts, no automated scanner).
**Learning:** Initial project state lacked basic protection against accidental secret exposure and artifact leakage. Virtual desktop environments (Xvfb/x11vnc) generate sensitive session artifacts that must be explicitly blocked.
**Prevention:** Implement comprehensive .gitignore patterns for secrets and session artifacts, and establish automated security gating in CI/CD.

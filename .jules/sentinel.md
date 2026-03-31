## 2024-03-30 - [Implement Secret Protection Layer]
**Vulnerability:** Risk of accidental commitment of hardcoded secrets or sensitive environment variables. This can lead to credential leakage and unauthorized access if the repository is shared or public.
**Learning:** Manual security checks are often overlooked. Automating secret scanning with a custom script and enforcing strict `.gitignore` rules provides a scalable defense-in-depth layer.
**Prevention:** Always use a `.gitignore` to block `.env` files and run automated scans for secret patterns before committing code.

## 2024-03-31 - [Hardening Security Scripts and Scanners]
**Vulnerability:** Security scripts themselves can be vulnerable to option injection or fragile execution (e.g., failing silently).
**Learning:** Using the `--` flag in `grep` is critical when searching for arbitrary patterns that might start with a hyphen. Combining `set -euo pipefail` with careful command placement ensures scripts fail-fast and handle errors predictably.
**Prevention:** Always use `--` to separate options from arguments in security tools, and enforce strict shell execution modes for reliability. Ensure consistency between scanner exclusions and `.gitignore`.

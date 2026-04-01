## 2024-03-31 - [Harden Security Scripts]
**Vulnerability:** Security scripts can be vulnerable to option injection.
**Learning:** Using `--` in `grep` is critical when searching for patterns starting with hyphens.
**Prevention:** Use `--` and `set -euo pipefail` in security tools.

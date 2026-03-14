## 2025-03-14 - [Security Enhancement] Hardened Script Execution and Secret Lifecycle
**Vulnerability:** The desktop startup script could be run as root, lacked robustness in shell execution, and had an undefined secret lifecycle for the VNC password.
**Learning:** Backgrounding services in a script that then exits immediately will trigger `EXIT` traps, which can prematurely delete necessary secrets. Using `wait` on the primary service ensures the script (and its traps or temporary files) stays active as long as the service is running. Targeted `pkill` using specific arguments (like display numbers) is safer than broad process name matching.
**Prevention:**
1. Prevent scripts from running as `root` to enforce least privilege.
2. Use `wait $PID` to manage the lifecycle of the script and its temporary assets.
3. Use `set -euo pipefail` for fail-fast behavior.
4. Use `printf "%s" "$SECRET"` to handle passwords securely without shell expansion risks.

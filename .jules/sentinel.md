## 2025-03-15 - [Security Learning] Process Orphaning in Desktop Scripts
**Vulnerability:** Starting background services (`&`) in a script without explicit cleanup leads to orphaned processes that persist after the script exits. This can leave insecure VNC sessions or shells active indefinitely.
**Learning:** Shell scripts serving as service wrappers must use `trap` with `pkill -P $$` (or similar) to ensure the entire process tree is terminated, maintaining the security state of the environment.
**Prevention:** Always implement a cleanup function triggered by EXIT/INT/TERM signals that terminates child processes using their PIDs or the parent PID.

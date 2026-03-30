## 2024-03-30 - [Implement Secret Protection Layer]
**Vulnerability:** Risk of accidental commitment of hardcoded secrets or sensitive environment variables. This can lead to credential leakage and unauthorized access if the repository is shared or public.
**Learning:** Manual security checks are often overlooked. Automating secret scanning with a custom script and enforcing strict `.gitignore` rules provides a scalable defense-in-depth layer.
**Prevention:** Always use a `.gitignore` to block `.env` files and run automated scans for secret patterns before committing code.

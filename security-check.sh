#!/bin/bash
# Sentinel Security Check - Repo Scanning
# Optimized for performance and security
set -euo pipefail

V=0
# Secret patterns to scan for
P=(
    "(API|ACCESS|PRIVATE)_KEY[[:space:]]*="
    "SECRET[[:space:]]*="
    "PASSWORD[[:space:]]*="
    "TOKEN[[:space:]]*="
    "sk_live_"
    "-----BEGIN[[:space:]]+(RSA|OPENSSH|PRIVATE)"
)

echo "🛡️ Starting Sentinel Security Scan..."

for p in "${P[@]}"; do
    # Scan files excluding .git, node_modules, and .jules.
    # Use -- to prevent pattern injection and handle patterns starting with hyphens.
    R=$(grep -rEi --exclude-dir={.git,node_modules,.jules} --exclude="security-check.sh" -- "$p" . || true)
    if [[ -n "$R" ]]; then
        echo "⚠️ Potential secret found for pattern: $p"
        echo "$R"
        V=$((V + $(echo "$R" | grep -v "^$" | wc -l)))
    fi
done

# Check for world-writable files (security risk for local privilege escalation)
W=$(find . -path "./.git" -prune -o -perm -2 -ls 2>/dev/null | grep -v "\.git" || true)
if [[ -n "$W" ]]; then
    echo "❌ Security risk: World-writable files detected:"
    echo "$W"
    V=$((V + 1))
fi

if [[ $V -eq 0 ]]; then
    echo "✅ Clean: No critical security patterns found."
else
    echo "❌ Total security issues found: $V"
    exit 1
fi

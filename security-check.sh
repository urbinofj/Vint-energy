#!/bin/bash
# Sentinel Security Check - Repo Scanning
set -euo pipefail
V=0
P=("(API|ACCESS|PRIVATE)_KEY[[:space:]]*=" "SECRET[[:space:]]*=" "PASSWORD[[:space:]]*=" "TOKEN[[:space:]]*=" "sk_live_" "-----BEGIN[[:space:]]+(RSA|OPENSSH|PRIVATE)")
for p in "${P[@]}"; do
    R=$(grep -rEi --exclude-dir={.git,node_modules,.jules} --exclude="security-check.sh" -- "$p" . || true)
    if [[ -n "$R" ]]; then
        echo "⚠️ Secret pattern found: $p"
        echo "$R"
        V=$((V + $(echo "$R" | grep -v "^$" | wc -l)))
    fi
done
W=$(find . -path "./.git" -prune -o -perm -2 -ls 2>/dev/null | grep -v "\.git" || true)
if [[ -n "$W" ]]; then
    echo "❌ World-writable found:"
    echo "$W"
    V=$((V + 1))
fi
[[ $V -eq 0 ]] && echo "✅ Clean." || (echo "❌ Total: $V" && exit 1)

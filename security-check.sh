#!/bin/bash
set -euo pipefail
echo "🛡️ Sentinel Scan..."
PATTERNS=(
    "(API|ACCESS|PRIVATE)_KEY[[:space:]]*="
    "SECRET[[:space:]]*="
    "PASSWORD[[:space:]]*="
    "TOKEN[[:space:]]*="
    "sk_live_"
    "-----BEGIN[[:space:]]+(RSA|OPENSSH|PRIVATE)"
)
for p in "${PATTERNS[@]}"; do
    grep -rEi --exclude-dir={.git,node_modules,.jules} -- "$p" . || true
done
echo "🔍 Writable files:"
find . -path './.git' -prune -o -perm -2 -ls
echo "🔍 Root check:"
for f in *.sh; do
    [ -f "$f" ] && ! grep -q "id -u" "$f" && echo "⚠️ No root check: $f"
done
echo "✅ Done."

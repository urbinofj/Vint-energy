#!/bin/bash
# Sentinel Security Check - Scanning for hardcoded secrets
set -euo pipefail
echo "🛡️ Running Sentinel Security Scan..."
# Patterns for common secrets, allowing for spaces around assignment
PATTERNS=("API_KEY[[:space:]]*=" "SECRET[[:space:]]*=" "PASSWORD[[:space:]]*=" "TOKEN[[:space:]]*=" "sk_live_" "sk_test_")
VIOLATIONS=0
for pattern in "${PATTERNS[@]}"; do
    RESULTS=$(grep -rEi --exclude="security-check.sh" --exclude-dir=".git" --exclude-dir="node_modules" --exclude-dir=".jules" -- "$pattern" . || true)
    if [[ -n "$RESULTS" ]]; then
        echo "⚠️ Potential secret found with pattern: $pattern"
        echo "$RESULTS"
        INSTANCES=$(echo "$RESULTS" | grep -c . || true)
        VIOLATIONS=$((VIOLATIONS + INSTANCES))
    fi
done
if [[ $VIOLATIONS -eq 0 ]]; then
    echo "✅ No secrets found."
else
    echo "❌ Total violations: $VIOLATIONS"
    exit 1
fi

#!/bin/bash
# Sentinel Security Check - Scanning for hardcoded secrets
set -euo pipefail
echo "🛡️ Running Sentinel Security Scan..."
PATTERNS="API_KEY[[:space:]]*=|SECRET[[:space:]]*=|PASSWORD[[:space:]]*=|TOKEN[[:space:]]*=|ACCESS_KEY[[:space:]]*=|PRIVATE_KEY[[:space:]]*=|sk_live_|sk_test_"
RESULTS=$(grep -rEi --exclude="security-check.sh" --exclude-dir=".git" --exclude-dir="node_modules" --exclude-dir=".jules" -- "$PATTERNS" . || true)
if [[ -n "$RESULTS" ]]; then
    echo "⚠️ Potential secrets found:"
    echo "$RESULTS"
    exit 1
fi
echo "✅ No secrets found."

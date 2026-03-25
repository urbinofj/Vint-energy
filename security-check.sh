#!/bin/bash
# Sentinel Security Check - Scanning for potential hardcoded secrets
echo "🛡️ Running Sentinel Security Scan..."
# List of patterns to search for
PATTERNS=("API_KEY=" "SECRET=" "PASSWORD=" "TOKEN=" "sk_live_" "sk_test_")
VIOLATIONS=0
for pattern in "${PATTERNS[@]}"; do
    if grep -rEi "$pattern" . --exclude="security-check.sh" --exclude-dir=".git" --exclude-dir="node_modules"; then
        echo "⚠️ Potential secret found with pattern: $pattern"
        ((VIOLATIONS++))
    fi
done
if [ $VIOLATIONS -eq 0 ]; then
    echo "✅ No hardcoded secrets found in the current scope."
else
    echo "❌ Total potential violations found: $VIOLATIONS"
    exit 1
fi

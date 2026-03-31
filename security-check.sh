#!/bin/bash
# Sentinel Security Check - Scanning for potential hardcoded secrets
set -euo pipefail

echo "🛡️ Running Sentinel Security Scan..."

# List of patterns to search for
PATTERNS=("API_KEY=" "SECRET=" "PASSWORD=" "TOKEN=" "sk_live_" "sk_test_")
VIOLATIONS=0

# Search for patterns, excluding current script and common non-source directories
for pattern in "${PATTERNS[@]}"; do
    # Options must come before --
    # Use -- to prevent pattern from being interpreted as a grep option
    # We append || true to prevent set -e from exiting when no matches are found
    RESULTS=$(grep -rEi --exclude="security-check.sh" --exclude-dir=".git" --exclude-dir="node_modules" --exclude-dir=".jules" -- "$pattern" . || true)

    if [[ -n "$RESULTS" ]]; then
        echo "⚠️ Potential secret found with pattern: $pattern"
        echo "$RESULTS"
        # Count instances safely using grep -c on the results
        INSTANCES=$(echo "$RESULTS" | grep -c . || true)
        VIOLATIONS=$((VIOLATIONS + INSTANCES))
    fi
done

if [[ $VIOLATIONS -eq 0 ]]; then
    echo "✅ No hardcoded secrets found in the current scope."
else
    echo "❌ Total potential violations found: $VIOLATIONS"
    exit 1
fi

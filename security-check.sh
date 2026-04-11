#!/bin/bash
# Sentinel Security Check - Scanning for hardcoded secrets
set -euo pipefail

echo "🛡️ Running Sentinel Security Scan..."

# Regex patterns for common secrets (assignment with optional spaces)
PATTERNS=(
    "(API|ACCESS|PRIVATE)_KEY[[:space:]]*="
    "SECRET[[:space:]]*="
    "PASSWORD[[:space:]]*="
    "TOKEN[[:space:]]*="
    "sk_live_"
    "sk_test_"
    "-----BEGIN[[:space:]]+(RSA|OPENSSH|PRIVATE)"
)

VIOLATIONS=0

# Search for patterns, excluding internal tools and common non-source directories
for pattern in "${PATTERNS[@]}"; do
    # --exclude-dir must come before --
    # -- ensures the pattern isn't interpreted as a grep option
    RESULTS=$(grep -rEi --exclude="security-check.sh" --exclude-dir={.git,node_modules,.jules} -- "$pattern" . || true)

    if [[ -n "$RESULTS" ]]; then
        echo "⚠️ Potential secret found with pattern: $pattern"
        echo "$RESULTS"
        INSTANCES=$(echo "$RESULTS" | grep -c . || true)
        VIOLATIONS=$((VIOLATIONS + INSTANCES))
    fi
done

if [[ $VIOLATIONS -eq 0 ]]; then
    echo "✅ No hardcoded secrets found."
else
    echo "❌ Total potential violations found: $VIOLATIONS"
    exit 1
fi

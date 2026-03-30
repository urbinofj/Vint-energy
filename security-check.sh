#!/bin/bash
# Sentinel Security Check - Scanning for potential hardcoded secrets
echo "🛡️ Running Sentinel Security Scan..."

# List of patterns to search for
PATTERNS=("API_KEY=" "SECRET=" "PASSWORD=" "TOKEN=" "sk_live_" "sk_test_")
VIOLATIONS=0

# Search for patterns, excluding current script and common non-source directories
# Explicitly search for patterns and increment VIOLATIONS for each instance found
for pattern in "${PATTERNS[@]}"; do
    RESULTS=$(grep -rEi "$pattern" . --exclude="security-check.sh" --exclude-dir=".git" --exclude-dir="node_modules" --exclude-dir=".jules")
    if [[ -n "$RESULTS" ]]; then
        echo "⚠️ Potential secret found with pattern: $pattern"
        echo "$RESULTS"
        # Correctly count the number of lines/instances found for each pattern
        INSTANCES=$(echo "$RESULTS" | wc -l)
        VIOLATIONS=$((VIOLATIONS + INSTANCES))
    fi
done

if [[ $VIOLATIONS -eq 0 ]]; then
    echo "✅ No hardcoded secrets found in the current scope."
else
    echo "❌ Total potential violations found: $VIOLATIONS"
    exit 1
fi

#!/bin/bash
# Test Scaleway Cockpit Logs Connection
# This script tests connectivity to Scaleway Cockpit logs endpoint

# Configuration
LOGS_PROJECT_ID="<project-id>"
LOGS_REGION="fr-par"
LOGS_ENDPOINT="https://${LOGS_PROJECT_ID}.logs.cockpit.${LOGS_REGION}.scw.cloud"

# You need to set these environment variables or use Scaleway config
# export SCW_ACCESS_KEY="your_access_key"
# export SCW_SECRET_KEY="your_secret_key"

echo "============================================"
echo "Scaleway Cockpit Logs Connection Test"
echo "============================================"
echo "Project ID: ${LOGS_PROJECT_ID}"
echo "Region: ${LOGS_REGION}"
echo "Endpoint: ${LOGS_ENDPOINT}"
echo ""

# Test 1: Basic connectivity
echo "[Test 1] Testing basic connectivity..."
HTTP_STATUS=$(curl -s -o /dev/null -w "%{http_code}" "${LOGS_ENDPOINT}" 2>&1)
echo "  HTTP Status: ${HTTP_STATUS}"
if [ "${HTTP_STATUS}" = "404" ] || [ "${HTTP_STATUS}" = "401" ] || [ "${HTTP_STATUS}" = "403" ]; then
    echo "  ✓ Server is reachable (authentication required)"
else
    echo "  ✗ Server is NOT reachable"
fi
echo ""

# Test 2: Test Loki API endpoint (requires auth)
echo "[Test 2] Testing Loki API labels endpoint..."
if [ -n "${SCW_ACCESS_KEY}" ] && [ -n "${SCW_SECRET_KEY}" ]; then
    # Get a token using Scaleway IAM
    TOKEN=$(curl -s -X POST \
        -H "Content-Type: application/json" \
        -d "{\"access_key\":\"${SCW_ACCESS_KEY}\",\"secret_key\":\"${SCW_SECRET_KEY}\"}" \
        "https://iam.scaleway.com/tokens" 2>/dev/null | jq -r '.token.id' 2>/dev/null)
    
    if [ -n "${TOKEN}" ] && [ "${TOKEN}" != "null" ]; then
        RESPONSE=$(curl -s "${LOGS_ENDPOINT}/loki/api/v1/labels" \
            -H "X-Scope-OrgID: ${LOGS_PROJECT_ID}" \
            -H "Authorization: Bearer ${TOKEN}")
        echo "  Response: ${RESPONSE}"
    else
        echo "  Could not obtain IAM token"
    fi
else
    echo "  Skipping - SCW_ACCESS_KEY and SCW_SECRET_KEY not set"
    echo "  To test with auth, set:"
    echo "    export SCW_ACCESS_KEY='your_access_key'"
    echo "    export SCW_SECRET_KEY='your_secret_key'"
fi
echo ""

# Test 3: Check Scaleway CLI config
echo "[Test 3] Checking Scaleway CLI configuration..."
if command -v scw &> /dev/null; then
    scw config info 2>&1 | head -20
else
    echo "  Scaleway CLI (scw) not installed"
fi
echo ""

# Test 4: List available Scaleway regions for Cockpit
echo "[Test 4] Scaleway Cockpit available regions..."
echo "  - fr-par (France - Paris)"
echo "  - nl-ams (Netherlands - Amsterdam)"
echo "  - pl-waw (Poland - Warsaw)"
echo ""

echo "============================================"
echo "To query logs, use one of these methods:"
echo "============================================"
echo ""
echo "Method 1: Using curl with Scaleway IAM token"
echo "  TOKEN=\$(scw iam token create --type=token -o json | jq -r '.access_key')"
echo "  curl -H \"X-Scope-OrgID: ${LOGS_PROJECT_ID}\" \\"
echo "       -H \"Authorization: Bearer \${TOKEN}\" \\"
echo "       \"${LOGS_ENDPOINT}/loki/api/v1/query_range?query={app=\\\"myapp\\\"}\""
echo ""
echo "Method 2: Using Grafana Loki CLI (logcli)"
echo "  export LOKI_ADDR=\"${LOGS_ENDPOINT}/loki/api/v1\""
echo "  export LOKI_ORG_ID=\"${LOGS_PROJECT_ID}\""
echo "  logcli query '{app=\"myapp\"}'"
echo ""
echo "Method 3: Using Scaleway CLI"
echo "  scw cockpit log query project-id=${LOGS_PROJECT_ID} query='{app=\"myapp\"}'"
echo ""
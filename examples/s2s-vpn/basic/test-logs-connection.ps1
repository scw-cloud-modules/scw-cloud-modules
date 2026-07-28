# Test Scaleway Cockpit Logs Connection - PowerShell Version
# This script tests connectivity to Scaleway Cockpit logs endpoint

# Configuration
$LogsProjectId = "<project-id>"
$LogsRegion = "fr-par"
$LogsEndpoint = "https://${LogsProjectId}.logs.cockpit.${LogsRegion}.scw.cloud"

Write-Host "============================================"
Write-Host "Scaleway Cockpit Logs Connection Test"
Write-Host "============================================"
Write-Host "Project ID: $LogsProjectId"
Write-Host "Region: $LogsRegion"
Write-Host "Endpoint: $LogsEndpoint"
Write-Host ""

# Test 1: Basic connectivity
Write-Host "[Test 1] Testing basic connectivity..."
try {
    $response = Invoke-WebRequest -Uri $LogsEndpoint -Method Head -UseBasicParsing -ErrorAction Stop
    $httpStatus = $response.StatusCode
} catch {
    $httpStatus = $_.Exception.Response.StatusCode.value__
}
Write-Host "  HTTP Status: $httpStatus"
if ($httpStatus -eq 404 -or $httpStatus -eq 401 -or $httpStatus -eq 403) {
    Write-Host "  [OK] Server is reachable (authentication required)" -ForegroundColor Green
} else {
    Write-Host "  [FAIL] Server is NOT reachable" -ForegroundColor Red
}
Write-Host ""

# Test 2: Test Loki API endpoint (requires auth)
Write-Host "[Test 2] Testing Loki API labels endpoint..."
if ($env:SCW_ACCESS_KEY -and $env:SCW_SECRET_KEY) {
    try {
        # Get a token using Scaleway IAM
        $authBody = @{
            access_key = $env:SCW_ACCESS_KEY
            secret_key = $env:SCW_SECRET_KEY
        } | ConvertTo-Json
        
        $tokenResponse = Invoke-RestMethod -Uri "https://iam.scaleway.com/tokens" -Method Post -Body $authBody -ContentType "application/json"
        $token = $tokenResponse.token.id
        
        if ($token) {
            $headers = @{
                "X-Scope-OrgID" = $LogsProjectId
                "Authorization" = "Bearer $token"
            }
            $response = Invoke-RestMethod -Uri "$LogsEndpoint/loki/api/v1/labels" -Headers $headers
            Write-Host "  Response: $($response | ConvertTo-Json -Depth 2)"
        } else {
            Write-Host "  Could not obtain IAM token"
        }
    } catch {
        Write-Host "  Error: $($_.Exception.Message)"
    }
} else {
    Write-Host "  Skipping - SCW_ACCESS_KEY and SCW_SECRET_KEY not set"
    Write-Host "  To test with auth, set:"
    Write-Host "    `$env:SCW_ACCESS_KEY='your_access_key'"
    Write-Host "    `$env:SCW_SECRET_KEY='your_secret_key'"
}
Write-Host ""

# Test 3: Check Scaleway CLI config
Write-Host "[Test 3] Checking Scaleway CLI configuration..."
if (Get-Command scw -ErrorAction SilentlyContinue) {
    scw config info 2>&1 | Select-Object -First 20
} else {
    Write-Host "  Scaleway CLI (scw) not installed"
    Write-Host "  Install from: https://github.com/scaleway/scaleway-cli"
}
Write-Host ""

# Test 4: List available Scaleway regions for Cockpit
Write-Host "[Test 4] Scaleway Cockpit available regions..."
Write-Host "  - fr-par (France - Paris)"
Write-Host "  - nl-ams (Netherlands - Amsterdam)"
Write-Host "  - pl-waw (Poland - Warsaw)"
Write-Host ""

Write-Host "============================================"
Write-Host "To query logs, use one of these methods:"
Write-Host "============================================"
Write-Host ""
Write-Host "Method 1: Using PowerShell with Scaleway IAM token"
Write-Host "  `$token = (scw iam token create --type=token -o json | ConvertFrom-Json).access_key"
Write-Host "  `$headers = @{ "
Write-Host "    'X-Scope-OrgID' = '$LogsProjectId'"
Write-Host "    'Authorization' = 'Bearer `$token'"
Write-Host "  }"
Write-Host "  Invoke-RestMethod -Uri '$LogsEndpoint/loki/api/v1/query_range?query={app=`"myapp`"}' -Headers `$headers"
Write-Host ""
Write-Host "Method 2: Using Grafana Loki CLI (logcli)"
Write-Host "  `$env:LOKI_ADDR = `"$LogsEndpoint/loki/api/v1`""
Write-Host "  `$env:LOKI_ORG_ID = `"$LogsProjectId`""
Write-Host "  logcli query '{app=`"myapp`"}'"
Write-Host ""
Write-Host "Method 3: Using Scaleway CLI"
Write-Host "  scw cockpit log query project-id=$LogsProjectId query='{app=`"myapp`"}'"
Write-Host ""
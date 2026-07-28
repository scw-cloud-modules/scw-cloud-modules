# ==============================================================================
# Generate Pre-Shared Key (PSK) for S2S VPN
# ==============================================================================
# This script generates a secure random pre-shared key for VPN authentication
#
# Usage:
#   .\generate-psk.ps1 [output_file]
#
# Examples:
#   .\generate-psk.ps1                    # Generate and display PSK
#   .\generate-psk.psk -output "my.key"   # Generate and save to file
# ==============================================================================

param(
    [Parameter(Position = 0)]
    [string]$OutputFile = ""
)

# Generate a secure random pre-shared key
function Generate-PSK {
    param(
        [int]$Length = 32
    )
    
    # Define allowed characters (alphanumeric + some special chars)
    # Avoiding characters that might cause issues in config files
    $allowedChars = [char[]]('A'..'Z' + 'a'..'z' + '0'..'9' + @('-','_'))
    
    # Generate random bytes
    $randomBytes = New-Object byte[] $Length
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($randomBytes)
    
    # Build the PSK from allowed characters
    $psk = -join ($randomBytes | ForEach-Object { $allowedChars[$_ % $allowedChars.Count] })
    
    # Dispose of the RNG
    $rng.Dispose()
    
    return $psk
}

# Main execution
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  S2S VPN Pre-Shared Key Generator" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Generate the PSK (32 characters - strong security)
$psk = Generate-PSK -Length 32

Write-Host "Generated Pre-Shared Key (PSK):" -ForegroundColor Yellow
Write-Host ""
Write-Host $psk -ForegroundColor Green -BackgroundColor Black
Write-Host ""

if ($OutputFile) {
    # Save to file
    $psk | Out-File -FilePath $OutputFile -Encoding utf8 -NoNewline
    Write-Host "PSK saved to: $OutputFile" -ForegroundColor Blue
    Write-Host ""
    Write-Host "WARNING: Keep this file secure! Delete it after copying the value." -ForegroundColor Red
} else {
    Write-Host "Copy this key and add it to your terraform.tfvars:" -ForegroundColor Blue
    Write-Host ""
    Write-Host "pre_shared_key = `"$psk`"" -ForegroundColor White
    Write-Host ""
}

# Security recommendations
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  Security Recommendations:" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Store this key securely (password manager, secrets vault)" -ForegroundColor Gray
Write-Host "2. Never commit this key to version control" -ForegroundColor Gray
Write-Host "3. Use at least 32 characters for strong security" -ForegroundColor Gray
Write-Host "4. Rotate keys periodically for production environments" -ForegroundColor Gray
Write-Host "5. The .gitignore file prevents accidental commits of sensitive files" -ForegroundColor Gray
Write-Host ""
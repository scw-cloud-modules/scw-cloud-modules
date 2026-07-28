# ==============================================================================
# S2S VPN Example - PowerShell Run Script
# ==============================================================================
# This script helps you run the Terraform example with proper logging
#
# Usage:
#   .\run.ps1 [command] [log_level]
#
# Commands:
#   init     - Initialize Terraform
#   plan     - Show execution plan
#   apply    - Apply configuration
#   destroy  - Destroy all resources
#   output   - Show outputs
#   clean    - Clean up Terraform files
#
# Log Levels:
#   TRACE    - Most verbose (includes all debug info)
#   DEBUG    - Detailed debugging information
#   INFO     - General information (default)
#   WARN     - Warnings only
#   ERROR    - Errors only
#
# Examples:
#   .\run.ps1 init              # Initialize with INFO logging
#   .\run.ps1 plan DEBUG        # Plan with DEBUG logging
#   .\run.ps1 apply DEBUG       # Apply with DEBUG logging
#   .\run.ps1 destroy           # Destroy resources
#   .\run.ps1 clean             # Remove .terraform and state files
# ==============================================================================

param(
    [Parameter(Position = 0)]
    [string]$Command = "help",
    
    [Parameter(Position = 1)]
    [ValidateSet("TRACE", "DEBUG", "INFO", "WARN", "ERROR")]
    [string]$LogLevel = "INFO"
)

# Script directory
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

# Colors
function Write-Info { Write-Host "[INFO] $args" -ForegroundColor Blue }
function Write-Success { Write-Host "[SUCCESS] $args" -ForegroundColor Green }
function Write-Warning { Write-Host "[WARNING] $args" -ForegroundColor Yellow }
function Write-Error { Write-Host "[ERROR] $args" -ForegroundColor Red }

function Write-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host "============================================================"
    Write-Host "  $Title"
    Write-Host "============================================================"
    Write-Host ""
}

# Load Scaleway credentials from .env file
function Load-SCWEnv {
    $envFile = $env:SCW_ENV_FILE
    if (-not $envFile) {
        $envFile = "$env:USERPROFILE\scw-runner\.env"
    }
    if (Test-Path $envFile) {
        Write-Info "Loading Scaleway credentials from: $envFile"
        Get-Content $envFile | ForEach-Object {
            if ($_ -match '^\s*([^#][^=]+)\s*=\s*(.+)\s*$') {
                $key = $matches[1].Trim()
                $value = $matches[2].Trim().Trim('"').Trim("'")
                Set-Variable -Name $key -Value $value -Scope Script
                Set-Item -Path "env:$key" -Value $value
            }
        }
        Write-Info "Scaleway credentials loaded successfully."
    } else {
        Write-Warning "Scaleway .env file not found at: $envFile"
        Write-Host "Please ensure your SCW_ACCESS_KEY and SCW_SECRET_KEY are configured."
        Write-Host "Set SCW_ENV_FILE environment variable to customize the .env file location."
    }
}

# Check if Terraform is installed
function Check-Terraform {
    # Try to find terraform in PATH first
    $terraform = Get-Command terraform -ErrorAction SilentlyContinue
    $foundInPath = $true
    
    # If not in PATH, check common installation locations
    if (-not $terraform) {
        $foundInPath = $false
        $commonPaths = @(
            "D:\Terraform\terraform.exe",
            "C:\Terraform\terraform.exe",
            "$env:ProgramFiles\Terraform\terraform.exe",
            "${env:ProgramFiles(x86)}\Terraform\terraform.exe",
            "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\HashiCorp.Terraform\terraform.exe"
        )
        
        foreach ($path in $commonPaths) {
            if (Test-Path $path) {
                $terraform = Get-Command $path -ErrorAction SilentlyContinue
                if ($terraform) {
                    # Add the directory to PATH for this session
                    $terraformDir = Split-Path -Parent $path
                    $env:PATH = "$terraformDir;$env:PATH"
                    Write-Info "Found Terraform at: $path"
                    break
                }
            }
        }
    }
    
    if (-not $terraform) {
        # Check TERRAFORM_HOME environment variable
        if ($env:TERRAFORM_HOME -and (Test-Path "$env:TERRAFORM_HOME\terraform.exe")) {
            $terraform = Get-Command "$env:TERRAFORM_HOME\terraform.exe" -ErrorAction SilentlyContinue
            if ($terraform) {
                $env:PATH = "$env:TERRAFORM_HOME;$env:PATH"
                Write-Info "Found Terraform via TERRAFORM_HOME at: $env:TERRAFORM_HOME"
            }
        }
    }
    
    if (-not $terraform) {
        Write-Error "Terraform is not installed or not in PATH."
        Write-Host "Visit: https://developer.hashicorp.com/terraform/downloads"
        Write-Host "Or run: winget install HashiCorp.Terraform"
        Write-Host ""
        Write-Host "If Terraform is installed in a custom location (e.g., D:\Terraform),"
        Write-Host "add it to your PATH or set the TERRAFORM_HOME environment variable:"
        Write-Host "  `$env:TERRAFORM_HOME = 'D:\Terraform'"
        Write-Host "  `$env:PATH = `$env:TERRAFORM_HOME + ';' + `$env:PATH"
        exit 1
    }
    
    $version = terraform version -json 2>$null | ConvertFrom-Json
    Write-Info "Terraform version: $($version.terraform_version)"
    if (-not $foundInPath) {
        Write-Info "Note: Terraform was found in a custom location. Consider adding it to your PATH."
    }
}

# Check if Scaleway CLI is installed and configured
function Check-ScalewayCLI {
    $scw = Get-Command scw -ErrorAction SilentlyContinue
    if (-not $scw) {
        Write-Warning "Scaleway CLI (scw) is not installed."
        Write-Host "Install from: https://github.com/scaleway/scaleway-cli"
        Write-Host "Or run: winget install scaleway.cli"
        return $false
    }
    
    # Try to get account info
    $accountInfo = scw account ssh-key list 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Info "Scaleway CLI is configured and connected."
        return $true
    } else {
        Write-Warning "Scaleway CLI is installed but may not be configured."
        Write-Host "Run 'scw init' to configure your credentials."
        return $false
    }
}

# Check Scaleway Cockpit status
function Check-Cockpit {
    Write-Header "Checking Scaleway Cockpit"
    $scw = Get-Command scw -ErrorAction SilentlyContinue
    if (-not $scw) {
        Write-Error "Scaleway CLI (scw) is not installed. Cannot check Cockpit."
        return
    }
    
    Write-Info "Checking Cockpit status..."
    
    # Try to list data sources
    Write-Host ""
    Write-Host "=== Cockpit Data Sources ===" -ForegroundColor Cyan
    scw cockpit data-source list --output json 2>$null | ConvertFrom-Json | Format-Table -AutoSize
    
    # Try to list contact points
    Write-Host ""
    Write-Host "=== Contact Points ===" -ForegroundColor Cyan
    scw cockpit contact-point list --output json 2>$null | ConvertFrom-Json | Format-Table -AutoSize
    
    # Try to list plans
    Write-Host ""
    Write-Host "=== Available Plans ===" -ForegroundColor Cyan
    scw cockpit plan list --output json 2>$null | ConvertFrom-Json | Format-Table -AutoSize
    
    Write-Host ""
    Write-Info "For more Cockpit commands, run: scw cockpit --help"
}

# Check if terraform.tfvars exists
function Check-Config {
    if (-not (Test-Path "terraform.tfvars")) {
        Write-Warning "terraform.tfvars not found!"
        Write-Info "Copying from terraform.tfvars.example..."
        Copy-Item "terraform.tfvars.example" "terraform.tfvars"
        Write-Info "Please edit terraform.tfvars with your values before running apply"
        Write-Host ""
        Write-Host "You can edit the file and then run: .\run.ps1 apply $LogLevel"
        exit 0
    }
}

# Setup logging
function Setup-Logging {
    $env:TF_LOG = $LogLevel
    $env:TF_LOG_PATH = "terraform.log"
    Write-Info "Log level set to: $LogLevel"
    Write-Info "Logs will be saved to: $ScriptDir\terraform.log"
}

# Initialize Terraform
function Cmd-Init {
    Write-Header "Initializing Terraform"
    Check-Terraform
    Setup-Logging
    
    if (-not (Test-Path ".terraform")) {
        terraform init
        Write-Success "Terraform initialized successfully!"
    } else {
        Write-Info "Terraform already initialized. Running terraform init -upgrade..."
        terraform init -upgrade
        Write-Success "Terraform upgraded successfully!"
    }
}

# Show Terraform plan
function Cmd-Plan {
    Write-Header "Generating Terraform Plan"
    Check-Terraform
    Check-Config
    Setup-Logging
    
    Write-Info "Creating execution plan..."
    terraform plan -out=tfplan
    
    Write-Success "Plan created successfully! Review tfplan or run '.\run.ps1 apply $LogLevel'"
}

# Apply Terraform configuration
function Cmd-Apply {
    Write-Header "Applying Terraform Configuration"
    Check-Terraform
    Check-Config
    Load-SCWEnv
    Setup-Logging
    
    Write-Warning "This will create resources in your Scaleway account."
    $confirm = Read-Host "Do you want to continue? (yes/no)"
    
    if ($confirm -ne "yes") {
        Write-Info "Aborted by user."
        exit 0
    }
    
    if (Test-Path "tfplan") {
        Write-Info "Applying saved plan..."
        terraform apply tfplan
    } else {
        Write-Info "No saved plan found. Running terraform apply directly..."
        terraform apply
    }
    
    Write-Success "Terraform apply completed!"
    Write-Info "Run '.\run.ps1 output' to see the outputs."
}

# Show outputs
function Cmd-Output {
    Write-Header "Terraform Outputs"
    Check-Terraform
    terraform output
}

# Destroy resources
function Cmd-Destroy {
    Write-Header "Destroying Terraform Resources"
    Check-Terraform
    Setup-Logging
    
    Write-Warning "This will DESTROY all resources created by this configuration!"
    $confirm = Read-Host "Are you sure? Type 'destroy' to confirm"
    
    if ($confirm -ne "destroy") {
        Write-Info "Aborted by user."
        exit 0
    }
    
    terraform destroy
    
    Write-Success "Resources destroyed!"
}

# Clean up Terraform files
function Cmd-Clean {
    Write-Header "Cleaning Up"
    
    if (Test-Path ".terraform") { Remove-Item -Recurse -Force ".terraform" }
    if (Test-Path ".terraform.lock.hcl") { Remove-Item -Force ".terraform.lock.hcl" }
    if (Test-Path "tfplan") { Remove-Item -Force "tfplan" }
    if (Test-Path "terraform.tfstate") { Remove-Item -Force "terraform.tfstate" }
    if (Test-Path "terraform.tfstate.backup") { Remove-Item -Force "terraform.tfstate.backup" }
    if (Test-Path "terraform.tfstate.*") { Remove-Item -Force "terraform.tfstate.*" }
    if (Test-Path "*.log") { Remove-Item -Force "*.log" }
    
    Write-Success "Cleanup completed!"
}

# Show help
function Show-Help {
    Write-Header "S2S VPN Example - Help"
    Write-Host "Usage: .\run.ps1 [command] [log_level]"
    Write-Host ""
    Write-Host "Commands:"
    Write-Host "  init     - Initialize Terraform"
    Write-Host "  plan     - Show execution plan"
    Write-Host "  apply    - Apply configuration"
    Write-Host "  destroy  - Destroy all resources"
    Write-Host "  output   - Show outputs"
    Write-Host "  clean    - Clean up Terraform files"
    Write-Host "  cockpit  - Check Scaleway Cockpit status"
    Write-Host "  scw      - Check Scaleway CLI and Cockpit status"
    Write-Host "  help     - Show this help message"
    Write-Host ""
    Write-Host "Log Levels (default: INFO):"
    Write-Host "  TRACE    - Most verbose"
    Write-Host "  DEBUG    - Detailed debugging"
    Write-Host "  INFO     - General information"
    Write-Host "  WARN     - Warnings only"
    Write-Host "  ERROR    - Errors only"
    Write-Host ""
    Write-Host "Examples:"
    Write-Host "  .\run.ps1 init              # Initialize with INFO logging"
    Write-Host "  .\run.ps1 plan DEBUG        # Plan with DEBUG logging"
    Write-Host "  .\run.ps1 apply DEBUG       # Apply with DEBUG logging"
    Write-Host "  .\run.ps1 destroy           # Destroy resources"
    Write-Host "  .\run.ps1 cockpit           # Check Cockpit status"
    Write-Host "  .\run.ps1 scw               # Check Scaleway CLI and Cockpit"
    Write-Host ""
}

# Main command handler
switch ($Command.ToLower()) {
    "init" { Cmd-Init }
    "plan" { Cmd-Plan }
    "apply" { Cmd-Apply }
    "destroy" { Cmd-Destroy }
    "output" { Cmd-Output }
    "clean" { Cmd-Clean }
    "cockpit" { Check-Cockpit }
    "scw" { Check-ScalewayCLI; Check-Cockpit }
    "help" { Show-Help }
    "--help" { Show-Help }
    "-h" { Show-Help }
    default {
        Write-Error "Unknown command: $Command"
        Show-Help
        exit 1
    }
}

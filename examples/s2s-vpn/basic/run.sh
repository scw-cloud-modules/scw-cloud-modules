#!/bin/bash
# ==============================================================================
# S2S VPN Example - Run Script
# ==============================================================================
# This script helps you run the Terraform example with proper logging
#
# Usage:
#   ./run.sh [command] [log_level]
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
#   ./run.sh init              # Initialize with INFO logging
#   ./run.sh plan DEBUG        # Plan with DEBUG logging
#   ./run.sh apply DEBUG       # Apply with DEBUG logging
#   ./run.sh destroy           # Destroy resources
#   ./run.sh clean             # Remove .terraform and state files
# ==============================================================================

set -e

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Default log level
LOG_LEVEL="${2:-INFO}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Print header
print_header() {
    echo ""
    echo "============================================================"
    echo "  $1"
    echo "============================================================"
    echo ""
}

# Check if terraform is installed
check_terraform() {
    if ! command -v terraform &> /dev/null; then
        print_error "Terraform is not installed. Please install Terraform first."
        echo "Visit: https://developer.hashicorp.com/terraform/downloads"
        exit 1
    fi
    print_info "Terraform version: $(terraform version -json | head -1)"
}

# Check if terraform.tfvars exists
check_config() {
    if [ ! -f "terraform.tfvars" ]; then
        print_warning "terraform.tfvars not found!"
        print_info "Copying from terraform.tfvars.example..."
        cp terraform.tfvars.example terraform.tfvars
        print_info "Please edit terraform.tfvars with your values before running apply"
        exit 0
    fi
}

# Setup logging
setup_logging() {
    export TF_LOG="$LOG_LEVEL"
    export TF_LOG_PATH="terraform.log"
    print_info "Log level set to: $LOG_LEVEL"
    print_info "Logs will be saved to: $SCRIPT_DIR/terraform.log"
}

# Initialize Terraform
cmd_init() {
    print_header "Initializing Terraform"
    check_terraform
    setup_logging
    
    if [ ! -d ".terraform" ]; then
        terraform init
        print_success "Terraform initialized successfully!"
    else
        print_info "Terraform already initialized. Running terraform init -upgrade..."
        terraform init -upgrade
        print_success "Terraform upgraded successfully!"
    fi
}

# Show Terraform plan
cmd_plan() {
    print_header "Generating Terraform Plan"
    check_terraform
    check_config
    setup_logging
    
    print_info "Creating execution plan..."
    terraform plan -out=tfplan
    
    print_success "Plan created successfully! Review tfplan or run './run.sh apply $LOG_LEVEL'"
}

# Apply Terraform configuration
cmd_apply() {
    print_header "Applying Terraform Configuration"
    check_terraform
    check_config
    setup_logging
    
    print_warning "This will create resources in your Scaleway account."
    read -p "Do you want to continue? (yes/no): " confirm
    
    if [ "$confirm" != "yes" ]; then
        print_info "Aborted by user."
        exit 0
    fi
    
    if [ -f "tfplan" ]; then
        print_info "Applying saved plan..."
        terraform apply tfplan
    else
        print_info "No saved plan found. Running terraform apply directly..."
        terraform apply
    fi
    
    print_success "Terraform apply completed!"
    print_info "Run './run.sh output' to see the outputs."
}

# Show outputs
cmd_output() {
    print_header "Terraform Outputs"
    check_terraform
    
    terraform output
}

# Destroy resources
cmd_destroy() {
    print_header "Destroying Terraform Resources"
    check_terraform
    setup_logging
    
    print_warning "This will DESTROY all resources created by this configuration!"
    read -p "Are you sure? Type 'destroy' to confirm: " confirm
    
    if [ "$confirm" != "destroy" ]; then
        print_info "Aborted by user."
        exit 0
    fi
    
    terraform destroy
    
    print_success "Resources destroyed!"
}

# Clean up Terraform files
cmd_clean() {
    print_header "Cleaning Up"
    
    rm -rf .terraform/
    rm -f .terraform.lock.hcl
    rm -f tfplan
    rm -f terraform.tfstate
    rm -f terraform.tfstate.backup
    rm -f terraform.tfstate.*
    rm -f *.log
    
    print_success "Cleanup completed!"
}

# Show help
show_help() {
    print_header "S2S VPN Example - Help"
    echo "Usage: ./run.sh [command] [log_level]"
    echo ""
    echo "Commands:"
    echo "  init     - Initialize Terraform"
    echo "  plan     - Show execution plan"
    echo "  apply    - Apply configuration"
    echo "  destroy  - Destroy all resources"
    echo "  output   - Show outputs"
    echo "  clean    - Clean up Terraform files"
    echo "  help     - Show this help message"
    echo ""
    echo "Log Levels (default: INFO):"
    echo "  TRACE    - Most verbose"
    echo "  DEBUG    - Detailed debugging"
    echo "  INFO     - General information"
    echo "  WARN     - Warnings only"
    echo "  ERROR    - Errors only"
    echo ""
    echo "Examples:"
    echo "  ./run.sh init              # Initialize with INFO logging"
    echo "  ./run.sh plan DEBUG        # Plan with DEBUG logging"
    echo "  ./run.sh apply DEBUG       # Apply with DEBUG logging"
    echo "  ./run.sh destroy           # Destroy resources"
    echo ""
}

# Main command handler
case "${1:-help}" in
    init)
        cmd_init
        ;;
    plan)
        cmd_plan
        ;;
    apply)
        cmd_apply
        ;;
    destroy)
        cmd_destroy
        ;;
    output)
        cmd_output
        ;;
    clean)
        cmd_clean
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        print_error "Unknown command: $1"
        show_help
        exit 1
        ;;
esac
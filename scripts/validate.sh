#!/bin/bash
# Terraform Module Validation Script
# This script validates all modules in the repository

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"
MODULES_DIR="$REPO_ROOT/modules"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=============================================="
echo "SCW Cloud Modules - Validation"
echo "=============================================="
echo ""

# Track validation status
VALIDATION_FAILED=0

# Validate each module
for module_dir in "$MODULES_DIR"/*/; do
    if [ ! -d "$module_dir" ]; then
        continue
    fi

    module_name=$(basename "$module_dir")
    
    echo -e "${YELLOW}Validating module: $module_name${NC}"
    echo "----------------------------------------------"
    
    # Check required files
    required_files=("main.tf" "variables.tf" "outputs.tf" "README.md")
    for file in "${required_files[@]}"; do
        if [ ! -f "$module_dir$file" ]; then
            echo -e "${RED}✗ Missing required file: $file${NC}"
            VALIDATION_FAILED=1
        else
            echo -e "${GREEN}✓ Found: $file${NC}"
        fi
    done
    
    # Initialize and validate with Terraform
    echo ""
    echo "Running terraform init..."
    cd "$module_dir"
    
    if terraform init -backend=false > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Terraform init successful${NC}"
    else
        echo -e "${RED}✗ Terraform init failed${NC}"
        VALIDATION_FAILED=1
        continue
    fi
    
    echo "Running terraform validate..."
    if terraform validate > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Terraform validate passed${NC}"
    else
        echo -e "${RED}✗ Terraform validate failed${NC}"
        VALIDATION_FAILED=1
    fi
    
    # Clean up .terraform directory
    rm -rf .terraform
    
    echo ""
done

# Check formatting
echo "=============================================="
echo "Checking Terraform formatting..."
echo "=============================================="

cd "$REPO_ROOT"
if terraform fmt -check -recursive modules/ > /dev/null 2>&1; then
    echo -e "${GREEN}✓ All files are properly formatted${NC}"
else
    echo -e "${YELLOW}⚠ Some files need formatting${NC}"
    echo "Run 'terraform fmt -recursive modules/' to fix"
    VALIDATION_FAILED=1
fi

echo ""
echo "=============================================="
if [ $VALIDATION_FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All validations passed!${NC}"
    exit 0
else
    echo -e "${RED}✗ Some validations failed${NC}"
    exit 1
fi
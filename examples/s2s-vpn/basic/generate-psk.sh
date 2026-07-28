#!/bin/bash
# ==============================================================================
# Generate Pre-Shared Key (PSK) for S2S VPN
# ==============================================================================
# This script generates a secure random pre-shared key for VPN authentication
#
# Usage:
#   ./generate-psk.sh [output_file]
#
# Examples:
#   ./generate-psk.sh                    # Generate and display PSK
#   ./generate-psk.sh -o my.key          # Generate and save to file
#   ./generate-psk.sh --output my.key    # Generate and save to file
# ==============================================================================

set -e

# Parse arguments
OUTPUT_FILE=""
while [[ $# -gt 0 ]]; do
    case $1 in
        -o|--output)
            OUTPUT_FILE="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            echo "Usage: ./generate-psk.sh [output_file]"
            echo "       ./generate-psk.sh -o output.key"
            exit 1
            ;;
    esac
done

# Script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Colors
YELLOW='\033[1;33m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
GRAY='\033[0;90m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Generate a secure random pre-shared key
generate_psk() {
    local length=${1:-32}
    # Generate random alphanumeric string with dashes and underscores
    # Using /dev/urandom for cryptographic randomness
    LC_ALL=C tr -dc 'A-Za-z0-9-_' < /dev/urandom | head -c "$length"
}

# Print header
print_header() {
    echo ""
    echo "============================================================"
    echo "  S2S VPN Pre-Shared Key Generator"
    echo "============================================================"
    echo ""
}

# Main execution
print_header

# Generate the PSK (32 characters - strong security)
PSK=$(generate_psk 32)

echo -e "${YELLOW}Generated Pre-Shared Key (PSK):${NC}"
echo ""
echo -e "${GREEN}$(echo $PSK | sed 's/^/  /')${NC}"
echo ""

if [ -n "$OUTPUT_FILE" ]; then
    # Save to file
    echo -n "$PSK" > "$OUTPUT_FILE"
    chmod 600 "$OUTPUT_FILE"
    echo -e "${BLUE}PSK saved to: $OUTPUT_FILE${NC}"
    echo ""
    echo -e "${RED}WARNING: Keep this file secure! Delete it after copying the value.${NC}"
else
    echo -e "${BLUE}Copy this key and add it to your terraform.tfvars:${NC}"
    echo ""
    echo "pre_shared_key = \"$PSK\""
    echo ""
fi

# Security recommendations
echo "============================================================"
echo "  Security Recommendations:"
echo "============================================================"
echo ""
echo -e "${GRAY}1. Store this key securely (password manager, secrets vault)${NC}"
echo -e "${GRAY}2. Never commit this key to version control${NC}"
echo -e "${GRAY}3. Use at least 32 characters for strong security${NC}"
echo -e "${GRAY}4. Rotate keys periodically for production environments${NC}"
echo -e "${GRAY}5. The .gitignore file prevents accidental commits of sensitive files${NC}"
echo ""
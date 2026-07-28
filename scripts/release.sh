#!/bin/bash
# Release Script for SCW Cloud Modules
# This script helps create versioned releases

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Default values
BUMP_TYPE="${1:-patch}"
MODULE="${2:-all}"

usage() {
    echo "Usage: $0 [bump_type] [module_name]"
    echo ""
    echo "Arguments:"
    echo "  bump_type   Version bump type: major, minor, patch (default: patch)"
    echo "  module_name Module to release or 'all' for all modules"
    echo ""
    echo "Examples:"
    echo "  $0 patch s2s-vpn    # Bump patch version for s2s-vpn"
    echo "  $0 minor all        # Bump minor version for all modules"
    echo "  $0 major            # Bump major version for all modules"
    exit 1
}

# Validate bump type
if [[ ! "$BUMP_TYPE" =~ ^(major|minor|patch)$ ]]; then
    echo -e "${RED}Invalid bump type: $BUMP_TYPE${NC}"
    usage
fi

echo "=============================================="
echo "SCW Cloud Modules - Release Helper"
echo "=============================================="
echo ""
echo "Bump type: $BUMP_TYPE"
echo "Module: $MODULE"
echo ""

# Get current version from latest tag
get_current_version() {
    local module=$1
    if [ "$module" == "all" ]; then
        git describe --tags --abbrev=0 2>/dev/null || echo "v0.0.0"
    else
        git describe --tags --abbrev=0 2>/dev/null | grep -E "^${module}-v" || echo "${module}-v0.0.0"
    fi
}

# Bump version
bump_version() {
    local current=$1
    local bump_type=$2
    
    # Remove 'v' prefix if present
    current="${current#v}"
    
    IFS='.' read -r major minor patch <<< "$current"
    
    case $bump_type in
        major)
            major=$((major + 1))
            minor=0
            patch=0
            ;;
        minor)
            minor=$((minor + 1))
            patch=0
            ;;
        patch)
            patch=$((patch + 1))
            ;;
    esac
    
    echo "${major}.${minor}.${patch}"
}

# Run validation first
echo -e "${YELLOW}Running validation...${NC}"
if [ -f "$SCRIPT_DIR/validate.sh" ]; then
    bash "$SCRIPT_DIR/validate.sh" || {
        echo -e "${RED}Validation failed. Aborting release.${NC}"
        exit 1
    }
else
    echo -e "${YELLOW}Warning: validate.sh not found, skipping validation${NC}"
fi

echo ""
echo -e "${GREEN}✓ Validation passed${NC}"
echo ""

# Calculate new version
current_version=$(get_current_version "$MODULE")
new_version=$(bump_version "$current_version" "$BUMP_TYPE")

echo "Current version: $current_version"
echo "New version: $new_version"
echo ""

# Confirm release
read -p "Create release v$new_version? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Release cancelled."
    exit 0
fi

# Create and push tag
tag_name="v${new_version}"
if [ "$MODULE" != "all" ]; then
    tag_name="${MODULE}-v${new_version}"
fi

echo ""
echo -e "${YELLOW}Creating tag: $tag_name${NC}"
git tag -a "$tag_name" -m "Release $tag_name"

echo -e "${GREEN}✓ Tag created${NC}"
echo ""
echo "Next steps:"
echo "1. Push the tag: git push origin $tag_name"
echo "2. GitHub Actions will create the release automatically"
echo ""
echo -e "${GREEN}Release preparation complete!${NC}"
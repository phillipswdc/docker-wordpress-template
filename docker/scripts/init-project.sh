#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Script directory and project root
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo -e "${GREEN}WordPress Docker Template Initialization${NC}"
echo "========================================"

# Function to get latest WordPress version from Docker Hub
get_latest_wordpress_version() {
    local php_version="${1:-8.3}"

    echo -e "\n${YELLOW}Fetching latest WordPress version from Docker Hub...${NC}"

    # Fetch tags from Docker Hub API for official WordPress image
    local response=$(curl -s "https://registry.hub.docker.com/v2/repositories/library/wordpress/tags?page_size=100")

    if [ $? -ne 0 ]; then
        echo -e "${RED}Error: Failed to fetch WordPress versions from Docker Hub${NC}"
        return 1
    fi

    # Extract the latest version with php8.3-apache
    local latest_version=$(echo "$response" | grep -o "\"name\":\"[0-9]*\.[0-9]*\.[0-9]*-php${php_version}-apache\"" | head -1 | sed 's/"name":"//g' | sed 's/"//g')

    if [ -z "$latest_version" ]; then
        echo -e "${RED}Error: Could not find WordPress version with PHP ${php_version}-apache${NC}"
        return 1
    fi

    echo "$latest_version"
}

# Function to get current version from Dockerfile
get_current_version() {
    local dockerfile="$1"
    if [ -f "$dockerfile" ]; then
        grep "^FROM" "$dockerfile" | sed 's/.*wordpress://g' | sed 's/FROM.*\///g'
    else
        echo ""
    fi
}

# Function to update Dockerfile
update_dockerfile() {
    local dockerfile="$1"
    local new_version="$2"
    local arch_prefix="$3"

    if [ ! -f "$dockerfile" ]; then
        echo -e "${RED}Error: Dockerfile not found: $dockerfile${NC}"
        return 1
    fi

    local current_version=$(get_current_version "$dockerfile")

    if [ "$current_version" == "$new_version" ]; then
        echo -e "${GREEN}✓ $(basename $dockerfile) already at latest version ($new_version)${NC}"
        return 0
    fi

    echo -e "${YELLOW}Updating $(basename $dockerfile): $current_version → $new_version${NC}"

    # Create backup
    cp "$dockerfile" "${dockerfile}.bak"

    # Update the FROM line
    if [ -n "$arch_prefix" ]; then
        sed -i.tmp "s|FROM ${arch_prefix}/wordpress:.*|FROM ${arch_prefix}/wordpress:${new_version}|g" "$dockerfile"
    else
        sed -i.tmp "s|FROM wordpress:.*|FROM wordpress:${new_version}|g" "$dockerfile"
    fi

    rm "${dockerfile}.tmp"

    echo -e "${GREEN}✓ Updated $(basename $dockerfile)${NC}"
}

# Main execution
main() {
    cd "$PROJECT_ROOT"

    # Get latest version
    latest_version=$(get_latest_wordpress_version "8.3")

    if [ $? -ne 0 ] || [ -z "$latest_version" ]; then
        echo -e "${RED}Failed to retrieve latest WordPress version${NC}"
        exit 1
    fi

    echo -e "${GREEN}Latest WordPress version: $latest_version${NC}"

    # Update AMD64 Dockerfile
    echo -e "\n${YELLOW}Checking AMD64 Dockerfile...${NC}"
    update_dockerfile "$PROJECT_ROOT/docker/wordpress.amd64.dockerfile" "$latest_version" ""

    # Update ARM64 Dockerfile
    echo -e "\n${YELLOW}Checking ARM64 Dockerfile...${NC}"
    update_dockerfile "$PROJECT_ROOT/docker/wordpress.arm64v8.dockerfile" "$latest_version" "arm64v8"

    echo -e "\n${GREEN}========================================"
    echo -e "Initialization complete!${NC}"
    echo -e "\nBackup files created with .bak extension"
    echo -e "You can now run: ${YELLOW}docker-compose build${NC}"
}

# Run main function
main

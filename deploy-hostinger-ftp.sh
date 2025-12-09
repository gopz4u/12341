#!/bin/bash

# Laravel Deployment Script for Hostinger via FTP
# Alternative deployment method using FTP/SFTP

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# FTP Configuration
FTP_HOST="ftp.your-domain.com"
FTP_USER="your-username"
FTP_PASS="your-password"
FTP_PATH="/public_html"

echo -e "${GREEN}=== Laravel FTP Deployment to Hostinger ===${NC}\n"

# Check if lftp is installed
if ! command -v lftp >/dev/null 2>&1; then
    echo -e "${RED}lftp is required. Install it with: sudo apt-get install lftp${NC}"
    exit 1
fi

# Create temporary directory for deployment
TEMP_DIR=$(mktemp -d)
echo -e "${YELLOW}Preparing files in: ${TEMP_DIR}${NC}"

# Copy files excluding unnecessary ones
rsync -av --progress \
    --exclude='.git' \
    --exclude='.gitignore' \
    --exclude='.env' \
    --exclude='node_modules' \
    --exclude='tests' \
    --exclude='storage/logs/*' \
    --exclude='storage/framework/cache/*' \
    --exclude='storage/framework/sessions/*' \
    --exclude='storage/framework/views/*' \
    --exclude='.idea' \
    --exclude='.vscode' \
    --exclude='*.log' \
    ./ "${TEMP_DIR}/"

# Upload via FTP
echo -e "${YELLOW}Uploading files via FTP...${NC}"

lftp -c "
set ftp:ssl-allow no
set ftp:passive-mode yes
open -u ${FTP_USER},${FTP_PASS} ${FTP_HOST}
cd ${FTP_PATH}
mirror --reverse --delete --verbose ${TEMP_DIR} .
bye
"

# Cleanup
rm -rf "${TEMP_DIR}"

echo -e "\n${GREEN}=== FTP Deployment Complete ===${NC}"
echo -e "${YELLOW}Note: You may need to manually set permissions and run artisan commands via SSH${NC}"

#!/bin/bash

# Laravel Deployment Script for Hostinger Shared Hosting
# This script helps deploy Laravel applications to Hostinger shared servers

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration - Update these values
REMOTE_HOST="your-domain.com"
REMOTE_USER="your-username"
REMOTE_PATH="/domains/your-domain.com/public_html"
SSH_KEY_PATH="~/.ssh/id_rsa"  # Optional: path to SSH key
LOCAL_PROJECT_PATH="."

# Laravel specific paths
LARAVEL_PUBLIC="public"
LARAVEL_STORAGE="storage"
LARAVEL_BOOTSTRAP="bootstrap/cache"

echo -e "${GREEN}=== Laravel Deployment to Hostinger ===${NC}\n"

# Check if required tools are installed
command -v rsync >/dev/null 2>&1 || { echo -e "${RED}rsync is required but not installed.${NC}" >&2; exit 1; }

# Step 1: Build assets (if using Laravel Mix/Vite)
if [ -f "package.json" ]; then
    echo -e "${YELLOW}Step 1: Building assets...${NC}"
    if command -v npm >/dev/null 2>&1; then
        npm install
        npm run build
    fi
fi

# Step 2: Optimize Laravel
echo -e "${YELLOW}Step 2: Optimizing Laravel...${NC}"
if [ -f "artisan" ]; then
    php artisan config:cache || true
    php artisan route:cache || true
    php artisan view:cache || true
    php artisan optimize || true
fi

# Step 3: Create deployment package
echo -e "${YELLOW}Step 3: Preparing files for deployment...${NC}"

# Files/directories to exclude
EXCLUDE_LIST=(
    ".git"
    ".gitignore"
    ".env"
    "node_modules"
    "tests"
    "phpunit.xml"
    ".phpunit.result.cache"
    "storage/logs/*"
    "storage/framework/cache/*"
    "storage/framework/sessions/*"
    "storage/framework/views/*"
    ".idea"
    ".vscode"
    "*.log"
    ".DS_Store"
)

# Build exclude string for rsync
EXCLUDE_ARGS=""
for item in "${EXCLUDE_LIST[@]}"; do
    EXCLUDE_ARGS="$EXCLUDE_ARGS --exclude=$item"
done

# Step 4: Deploy via rsync (SSH)
echo -e "${YELLOW}Step 4: Deploying files to server...${NC}"
echo -e "Connecting to: ${REMOTE_USER}@${REMOTE_HOST}"
echo -e "Remote path: ${REMOTE_PATH}"

# Use rsync with SSH
rsync -avz --progress \
    $EXCLUDE_ARGS \
    --delete \
    -e "ssh -i ${SSH_KEY_PATH}" \
    "${LOCAL_PROJECT_PATH}/" \
    "${REMOTE_USER}@${REMOTE_HOST}:${REMOTE_PATH}/"

echo -e "${GREEN}Files deployed successfully!${NC}\n"

# Step 5: Run post-deployment commands via SSH
echo -e "${YELLOW}Step 5: Running post-deployment commands...${NC}"

ssh -i "${SSH_KEY_PATH}" "${REMOTE_USER}@${REMOTE_HOST}" << 'ENDSSH'
    cd /domains/your-domain.com/public_html
    
    # Set proper permissions
    chmod -R 755 storage bootstrap/cache
    chmod -R 755 public
    
    # Run migrations (uncomment if needed)
    # php artisan migrate --force
    
    # Clear and cache config
    php artisan config:clear
    php artisan cache:clear
    php artisan route:clear
    php artisan view:clear
    
    # Cache for production
    php artisan config:cache
    php artisan route:cache
    php artisan view:cache
    
    echo "Post-deployment commands completed!"
ENDSSH

echo -e "\n${GREEN}=== Deployment Complete ===${NC}"
echo -e "${GREEN}Your Laravel application has been deployed to Hostinger!${NC}"

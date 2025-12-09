#!/bin/bash

# Quick Update Script for Live Laravel Project on Hostinger
# Use this script to update an existing Laravel installation

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${GREEN}Laravel Live Update Script${NC}"
echo "=============================="

# Check if we're in a Laravel project
if [ ! -f "artisan" ]; then
    echo -e "${RED}Error: artisan file not found. Are you in a Laravel project directory?${NC}"
    exit 1
fi

# Backup reminder
echo -e "${YELLOW}⚠️  IMPORTANT: Make sure you have backed up your database and .env file before proceeding!${NC}"
read -p "Have you backed up? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${RED}Please backup first!${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Updating dependencies...${NC}"
composer install --no-dev --optimize-autoloader

echo -e "${YELLOW}Step 2: Optimizing autoloader...${NC}"
composer dump-autoload --optimize

echo -e "${YELLOW}Step 3: Clearing all caches...${NC}"
php artisan optimize:clear

echo -e "${YELLOW}Step 4: Rebuilding production caches...${NC}"
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Check for migrations
if [ -d "database/migrations" ]; then
    echo ""
    read -p "Do you have new database migrations to run? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Step 5: Running migrations...${NC}"
        php artisan migrate --force
    fi
fi

echo ""
echo -e "${GREEN}✅ Local preparation complete!${NC}"
echo ""
echo -e "${YELLOW}Next steps on your Hostinger server:${NC}"
echo "1. Upload the updated files via FTP/SFTP"
echo "2. If you have SSH access, run these commands on the server:"
echo "   cd /path/to/your/laravel/project"
echo "   composer install --no-dev --optimize-autoloader"
echo "   php artisan migrate --force  # if you have new migrations"
echo "   php artisan optimize:clear"
echo "   php artisan optimize"
echo ""
echo -e "${GREEN}Update complete!${NC}"

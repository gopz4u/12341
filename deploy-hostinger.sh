#!/bin/bash

# Laravel Deployment Script for Hostinger Shared Hosting
# This script helps deploy/update Laravel applications on Hostinger

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration - UPDATE THESE VALUES
REMOTE_HOST="your-ftp-host.com"
REMOTE_USER="your-ftp-username"
REMOTE_PASS="your-ftp-password"
REMOTE_PATH="/domains/yourdomain.com/public_html"
REMOTE_LARAVEL_PATH="/domains/yourdomain.com"  # Parent directory for Laravel files
LOCAL_PROJECT_PATH="."

echo -e "${GREEN}Laravel Hostinger Deployment Script${NC}"
echo "======================================"

# Check if we're in a Laravel project
if [ ! -f "artisan" ]; then
    echo -e "${RED}Error: artisan file not found. Are you in a Laravel project directory?${NC}"
    exit 1
fi

# Check if composer is installed
if ! command -v composer &> /dev/null; then
    echo -e "${RED}Error: Composer is not installed${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Installing/updating dependencies...${NC}"
composer install --no-dev --optimize-autoloader

echo -e "${YELLOW}Step 2: Optimizing autoloader...${NC}"
composer dump-autoload --optimize

echo -e "${YELLOW}Step 3: Clearing caches...${NC}"
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

echo -e "${YELLOW}Step 4: Building production caches...${NC}"
php artisan config:cache
php artisan route:cache
php artisan view:cache

echo -e "${YELLOW}Step 5: Creating deployment package...${NC}"

# Create temporary directory for deployment
TEMP_DIR=$(mktemp -d)
DEPLOY_DIR="$TEMP_DIR/laravel-deploy"

mkdir -p "$DEPLOY_DIR"

# Copy Laravel files (excluding public folder)
echo "Copying Laravel application files..."
rsync -av --progress \
    --exclude='.git' \
    --exclude='.env' \
    --exclude='node_modules' \
    --exclude='storage/logs/*' \
    --exclude='storage/framework/cache/*' \
    --exclude='storage/framework/sessions/*' \
    --exclude='storage/framework/views/*' \
    --exclude='public' \
    --exclude='tests' \
    --exclude='.idea' \
    --exclude='.vscode' \
    "$LOCAL_PROJECT_PATH/" "$DEPLOY_DIR/"

# Copy public folder contents separately
mkdir -p "$DEPLOY_DIR/public_html"
echo "Copying public folder contents..."
rsync -av --progress \
    --exclude='.git' \
    "$LOCAL_PROJECT_PATH/public/" "$DEPLOY_DIR/public_html/"

# Create .htaccess for public_html if it doesn't exist
if [ ! -f "$DEPLOY_DIR/public_html/.htaccess" ]; then
    echo "Creating .htaccess file..."
    cat > "$DEPLOY_DIR/public_html/.htaccess" << 'EOF'
<IfModule mod_rewrite.c>
    <IfModule mod_negotiation.c>
        Options -MultiViews -Indexes
    </IfModule>

    RewriteEngine On

    # Handle Authorization Header
    RewriteCond %{HTTP:Authorization} .
    RewriteRule .* - [E=HTTP_AUTHORIZATION:%{HTTP:Authorization}]

    # Redirect Trailing Slashes If Not A Folder...
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteCond %{REQUEST_URI} (.+)/$
    RewriteRule ^ %1 [L,R=301]

    # Send Requests To Front Controller...
    RewriteCond %{REQUEST_FILENAME} !-d
    RewriteCond %{REQUEST_FILENAME} !-f
    RewriteRule ^ index.php [L]
</IfModule>
EOF
fi

# Create index.php for public_html (pointing to parent directory)
echo "Updating index.php for shared hosting structure..."
cat > "$DEPLOY_DIR/public_html/index.php" << 'EOF'
<?php

use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

/*
|--------------------------------------------------------------------------
| Check If The Application Is Under Maintenance
|--------------------------------------------------------------------------
*/

if (file_exists($maintenance = __DIR__.'/../storage/framework/maintenance.php')) {
    require $maintenance;
}

/*
|--------------------------------------------------------------------------
| Register The Auto Loader
|--------------------------------------------------------------------------
*/

require __DIR__.'/../vendor/autoload.php';

/*
|--------------------------------------------------------------------------
| Run The Application
|--------------------------------------------------------------------------
*/

$app = require_once __DIR__.'/../bootstrap/app.php';

$kernel = $app->make(Kernel::class);

$response = $kernel->handle(
    $request = Request::capture()
)->send();

$kernel->terminate($request, $response);
EOF

echo -e "${GREEN}Deployment package created at: $DEPLOY_DIR${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo "1. Upload the contents of '$DEPLOY_DIR' to your Hostinger server:"
echo "   - Upload everything EXCEPT 'public_html' to: $REMOTE_LARAVEL_PATH"
echo "   - Upload contents of 'public_html' to: $REMOTE_PATH"
echo ""
echo "2. On the server, ensure .env file exists and is configured"
echo ""
echo "3. Set permissions:"
echo "   chmod -R 755 storage"
echo "   chmod -R 755 bootstrap/cache"
echo ""
echo "4. If you have SSH access, run:"
echo "   php artisan migrate --force"
echo "   php artisan config:cache"
echo "   php artisan route:cache"
echo ""
echo -e "${GREEN}Deployment package ready!${NC}"

# Optional: Create a ZIP file for easy upload
read -p "Create a ZIP file for upload? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    ZIP_FILE="laravel-deploy-$(date +%Y%m%d-%H%M%S).zip"
    echo "Creating ZIP file: $ZIP_FILE"
    cd "$TEMP_DIR"
    zip -r "$ZIP_FILE" laravel-deploy/
    mv "$ZIP_FILE" "$OLDPWD/"
    echo -e "${GREEN}ZIP file created: $OLDPWD/$ZIP_FILE${NC}"
fi

# Cleanup
read -p "Remove temporary files? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$TEMP_DIR"
    echo "Temporary files removed"
fi

echo -e "${GREEN}Deployment preparation complete!${NC}"

#!/bin/bash

################################################################################
# Laravel FTP Deployment Helper Script
# 
# This script helps prepare your Laravel application for FTP deployment
# to Hostinger shared hosting (when SSH is not available).
#
# Usage: bash deploy-ftp.sh
################################################################################

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}==>${NC} $1"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║   Laravel FTP Deployment Preparation Script          ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if we're in a Laravel directory
if [ ! -f "artisan" ]; then
    print_error "Not a Laravel project directory!"
    exit 1
fi

# Create deployment directory
DEPLOY_DIR="laravel-deploy-$(date +%Y%m%d-%H%M%S)"
print_status "Creating deployment package in: $DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"

# Step 1: Install production dependencies
print_status "Installing production dependencies..."
if command -v composer >/dev/null 2>&1; then
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
    print_success "Dependencies installed"
else
    print_error "Composer not found!"
    exit 1
fi

# Step 2: Optimize application
print_status "Optimizing application..."
php artisan config:cache
php artisan route:cache
php artisan view:cache
print_success "Application optimized"

# Step 3: Copy necessary files
print_status "Copying application files..."

# Create directory structure
mkdir -p "$DEPLOY_DIR/public_html"
mkdir -p "$DEPLOY_DIR/laravel"

# Copy public folder contents to public_html
print_status "Copying public folder to public_html..."
cp -r public/* "$DEPLOY_DIR/public_html/" 2>/dev/null || true
cp public/.htaccess "$DEPLOY_DIR/public_html/" 2>/dev/null || true

# Copy Laravel application files to laravel folder
print_status "Copying Laravel application files..."
directories=("app" "bootstrap" "config" "database" "resources" "routes" "storage" "vendor")
for dir in "${directories[@]}"; do
    if [ -d "$dir" ]; then
        cp -r "$dir" "$DEPLOY_DIR/laravel/"
        print_success "Copied $dir"
    fi
done

# Copy important files
files=("artisan" "composer.json" "composer.lock" ".env.example")
for file in "${files[@]}"; do
    if [ -f "$file" ]; then
        cp "$file" "$DEPLOY_DIR/laravel/"
    fi
done

# Step 4: Create modified index.php for public_html
print_status "Creating modified index.php..."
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

require __DIR__.'/../laravel/vendor/autoload.php';

$app = require_once __DIR__.'/../laravel/bootstrap/app.php';

$kernel = $app->make(Kernel::class);

$response = $kernel->handle(
    $request = Request::capture()
)->send();

$kernel->terminate($request, $response);
EOF

print_success "Modified index.php created"

# Step 5: Create .htaccess for public_html
print_status "Creating .htaccess..."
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

# Disable directory browsing
Options -Indexes

# PHP Settings
<IfModule mod_php7.c>
    php_value upload_max_filesize 128M
    php_value post_max_size 128M
    php_value max_execution_time 300
    php_value max_input_time 300
</IfModule>
EOF

print_success ".htaccess created"

# Step 6: Set proper permissions for storage
print_status "Setting storage permissions..."
chmod -R 775 "$DEPLOY_DIR/laravel/storage"
chmod -R 775 "$DEPLOY_DIR/laravel/bootstrap/cache"
print_success "Permissions set"

# Step 7: Create deployment instructions
print_status "Creating deployment instructions..."
cat > "$DEPLOY_DIR/DEPLOYMENT_INSTRUCTIONS.txt" << 'EOF'
╔═══════════════════════════════════════════════════════════════╗
║           HOSTINGER FTP DEPLOYMENT INSTRUCTIONS               ║
╚═══════════════════════════════════════════════════════════════╝

1. CONNECT TO HOSTINGER VIA FTP
   - Host: ftp.your-domain.com
   - Username: Your FTP username
   - Password: Your FTP password
   - Port: 21

2. BACKUP YOUR CURRENT SITE
   - Download current files from server
   - Export your database from phpMyAdmin

3. UPLOAD FILES
   a) Upload contents of 'public_html' folder to:
      /domains/your-domain.com/public_html/
      
   b) Upload contents of 'laravel' folder to:
      /domains/your-domain.com/laravel/
      
   Note: If 'laravel' folder doesn't exist, create it first!

4. CONFIGURE ENVIRONMENT
   - Rename .env.example to .env in /laravel/ directory
   - Edit .env with your production settings:
     * APP_ENV=production
     * APP_DEBUG=false
     * Database credentials
     * APP_URL=https://your-domain.com

5. SET PERMISSIONS (via FTP or Hostinger File Manager)
   - /laravel/storage → 775 or 777
   - /laravel/bootstrap/cache → 775 or 777

6. RUN DATABASE MIGRATIONS
   If you have SSH access:
     ssh to server
     cd /domains/your-domain.com/laravel
     php artisan migrate --force
   
   If no SSH access:
     Upload your database.sql via phpMyAdmin

7. GENERATE APP KEY (if new installation)
   If SSH available:
     php artisan key:generate
   
   If no SSH:
     Generate locally and copy to .env:
     php artisan key:generate --show

8. CLEAR CACHES (if SSH available)
   cd /domains/your-domain.com/laravel
   php artisan cache:clear
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache

9. TEST YOUR SITE
   - Visit https://your-domain.com
   - Check functionality
   - Review error logs if issues occur

10. TROUBLESHOOTING
    - 500 Error: Check storage permissions and .env file
    - 404 Error: Check .htaccess in public_html
    - Database Error: Verify .env database credentials
    - View error logs in Hostinger control panel

═══════════════════════════════════════════════════════════════

DIRECTORY STRUCTURE ON SERVER:
domains/
└── your-domain.com/
    ├── public_html/          ← public/* files go here
    │   ├── index.php
    │   ├── .htaccess
    │   ├── css/
    │   ├── js/
    │   └── images/
    └── laravel/              ← Laravel app files go here
        ├── app/
        ├── bootstrap/
        ├── config/
        ├── database/
        ├── resources/
        ├── routes/
        ├── storage/
        ├── vendor/
        ├── .env
        └── artisan

═══════════════════════════════════════════════════════════════
EOF

print_success "Instructions created"

# Step 8: Create archive
print_status "Creating compressed archive..."
if command -v zip >/dev/null 2>&1; then
    cd "$DEPLOY_DIR"
    zip -r "../${DEPLOY_DIR}.zip" . -q
    cd ..
    print_success "Archive created: ${DEPLOY_DIR}.zip"
else
    print_warning "zip command not found, skipping archive creation"
fi

# Summary
echo ""
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║      Deployment Package Created Successfully!        ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""
print_success "Deployment folder: $DEPLOY_DIR"
if [ -f "${DEPLOY_DIR}.zip" ]; then
    print_success "Deployment archive: ${DEPLOY_DIR}.zip"
fi
echo ""
print_status "Next steps:"
echo "  1. Read DEPLOYMENT_INSTRUCTIONS.txt in the deployment folder"
echo "  2. Create .env file from .env.example with your production settings"
echo "  3. Upload files via FTP to your Hostinger server"
echo "  4. Set proper permissions for storage directories"
echo "  5. Test your application"
echo ""
print_warning "Remember to:"
echo "  • Backup your current live site before deploying"
echo "  • Update your .env file with production credentials"
echo "  • Run migrations after deployment"
echo "  • Clear all caches after deployment"
echo ""

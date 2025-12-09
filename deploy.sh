#!/bin/bash

#############################################
# Laravel Deployment Script for Hostinger
# Usage: ./deploy.sh [options]
#############################################

set -e

# Configuration - UPDATE THESE VALUES
PROJECT_DIR="/home/u123456789/public_html"  # Your Laravel project directory
GIT_BRANCH="main"                            # Your git branch (main, master, production, etc.)
PHP_PATH="php"                               # PHP path (use php8.1 or php8.2 if needed)

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Functions
print_status() {
    echo -e "${GREEN}[✓]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[!]${NC} $1"
}

print_error() {
    echo -e "${RED}[✗]${NC} $1"
}

# Start deployment
echo "=========================================="
echo "   Laravel Deployment Script"
echo "   $(date)"
echo "=========================================="
echo ""

# Navigate to project directory
cd "$PROJECT_DIR" || {
    print_error "Failed to navigate to project directory: $PROJECT_DIR"
    exit 1
}
print_status "Changed to project directory: $PROJECT_DIR"

# Enable maintenance mode
print_status "Enabling maintenance mode..."
$PHP_PATH artisan down --refresh=15 --retry=60 || true

# Pull latest changes from git
print_status "Pulling latest changes from git..."
git fetch origin
git reset --hard origin/$GIT_BRANCH
print_status "Git pull completed"

# Install/update Composer dependencies
print_status "Installing Composer dependencies..."
if [ -f "composer.phar" ]; then
    $PHP_PATH composer.phar install --no-dev --optimize-autoloader --no-interaction
else
    composer install --no-dev --optimize-autoloader --no-interaction
fi
print_status "Composer dependencies installed"

# Run database migrations
print_status "Running database migrations..."
$PHP_PATH artisan migrate --force
print_status "Migrations completed"

# Clear all caches
print_status "Clearing caches..."
$PHP_PATH artisan cache:clear
$PHP_PATH artisan config:clear
$PHP_PATH artisan route:clear
$PHP_PATH artisan view:clear
print_status "Caches cleared"

# Rebuild caches for production
print_status "Building production caches..."
$PHP_PATH artisan config:cache
$PHP_PATH artisan route:cache
$PHP_PATH artisan view:cache
print_status "Production caches built"

# Optimize the application
print_status "Optimizing application..."
$PHP_PATH artisan optimize
print_status "Application optimized"

# Set correct permissions
print_status "Setting file permissions..."
chmod -R 755 storage 2>/dev/null || print_warning "Could not set storage permissions"
chmod -R 755 bootstrap/cache 2>/dev/null || print_warning "Could not set bootstrap/cache permissions"
print_status "Permissions set"

# Create storage link if not exists
if [ ! -L "public/storage" ]; then
    print_status "Creating storage symbolic link..."
    $PHP_PATH artisan storage:link
fi

# Restart queue workers (if using queues)
print_status "Restarting queue workers..."
$PHP_PATH artisan queue:restart 2>/dev/null || print_warning "No queue workers running"

# Disable maintenance mode
print_status "Disabling maintenance mode..."
$PHP_PATH artisan up

echo ""
echo "=========================================="
echo -e "${GREEN}   Deployment completed successfully!${NC}"
echo "   $(date)"
echo "=========================================="

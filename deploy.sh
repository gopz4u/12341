#!/bin/bash

################################################################################
# Laravel Deployment Script for Hostinger Shared Hosting
# 
# This script automates the deployment process for Laravel applications
# on Hostinger shared hosting with SSH access.
#
# Usage: bash deploy.sh [environment]
# Example: bash deploy.sh production
################################################################################

set -e  # Exit on any error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
ENVIRONMENT=${1:-production}
APP_DIR=$(pwd)
PHP_PATH=$(which php)

# Function to print colored output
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

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Start deployment
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║     Laravel Deployment Script - Hostinger            ║"
echo "║     Environment: $ENVIRONMENT                        ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if we're in a Laravel directory
if [ ! -f "artisan" ]; then
    print_error "Not a Laravel project directory! artisan file not found."
    exit 1
fi

print_success "Laravel project detected"

# Step 1: Enable maintenance mode
print_status "Enabling maintenance mode..."
$PHP_PATH artisan down --retry=60 || print_warning "Could not enable maintenance mode"

# Step 2: Git pull latest changes
if [ -d ".git" ]; then
    print_status "Pulling latest changes from Git..."
    
    # Stash any local changes
    if git diff-index --quiet HEAD --; then
        print_success "Working directory clean"
    else
        print_warning "Stashing local changes..."
        git stash
    fi
    
    # Pull latest changes
    git pull origin $(git branch --show-current)
    print_success "Code updated from repository"
else
    print_warning "Not a Git repository, skipping git pull"
fi

# Step 3: Install/Update Composer dependencies
if command_exists composer; then
    print_status "Installing Composer dependencies..."
    composer install --no-interaction --prefer-dist --optimize-autoloader --no-dev
    print_success "Composer dependencies installed"
else
    print_warning "Composer not found. Make sure vendor directory is uploaded manually."
fi

# Step 4: Clear all caches
print_status "Clearing application caches..."
$PHP_PATH artisan cache:clear
$PHP_PATH artisan config:clear
$PHP_PATH artisan route:clear
$PHP_PATH artisan view:clear
print_success "Caches cleared"

# Step 5: Run database migrations
print_status "Running database migrations..."
if $PHP_PATH artisan migrate --force --no-interaction; then
    print_success "Migrations completed successfully"
else
    print_error "Migration failed!"
    print_warning "Disabling maintenance mode due to error..."
    $PHP_PATH artisan up
    exit 1
fi

# Step 6: Optimize for production
print_status "Optimizing application for production..."
$PHP_PATH artisan config:cache
$PHP_PATH artisan route:cache
$PHP_PATH artisan view:cache

# Cache events if Laravel 9+
if $PHP_PATH artisan list | grep -q "event:cache"; then
    $PHP_PATH artisan event:cache
fi

print_success "Application optimized"

# Step 7: Set proper permissions
print_status "Setting directory permissions..."
chmod -R 775 storage bootstrap/cache 2>/dev/null || print_warning "Could not set permissions (might need manual adjustment)"
print_success "Permissions updated"

# Step 8: Clear OPcache (if available)
if command_exists cachetool; then
    print_status "Clearing OPcache..."
    cachetool opcache:reset || print_warning "Could not clear OPcache"
fi

# Step 9: Restart queue workers (if using queues)
if $PHP_PATH artisan queue:restart 2>/dev/null; then
    print_success "Queue workers restarted"
fi

# Step 10: Disable maintenance mode
print_status "Disabling maintenance mode..."
$PHP_PATH artisan up
print_success "Application is now live!"

# Final status
echo ""
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║            Deployment Completed Successfully!        ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Display application info
echo ""
print_status "Application Information:"
$PHP_PATH artisan --version
echo ""

# Show recent logs if available
if [ -f "storage/logs/laravel.log" ]; then
    print_status "Recent log entries (last 5):"
    tail -n 5 storage/logs/laravel.log || echo "No recent logs"
fi

echo ""
print_success "Deployment finished at $(date)"
echo ""
echo "🚀 Your Laravel application has been deployed!"
echo ""

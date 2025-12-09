#!/bin/bash

################################################################################
# Laravel Optimization Script for Hostinger
# 
# Run this script after deployment to optimize your Laravel application
# for production performance.
#
# Usage: bash optimize.sh
################################################################################

set -e

# Colors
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
echo "║        Laravel Optimization Script                    ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"

# Check if we're in Laravel directory
if [ ! -f "artisan" ]; then
    print_error "Not a Laravel project directory!"
    exit 1
fi

PHP_PATH=$(which php)

# Step 1: Clear all caches
print_status "Step 1: Clearing all caches..."
$PHP_PATH artisan cache:clear
print_success "Application cache cleared"

$PHP_PATH artisan config:clear
print_success "Configuration cache cleared"

$PHP_PATH artisan route:clear
print_success "Route cache cleared"

$PHP_PATH artisan view:clear
print_success "View cache cleared"

# Clear compiled files
if [ -f "bootstrap/cache/compiled.php" ]; then
    rm -f bootstrap/cache/compiled.php
    print_success "Compiled file removed"
fi

if [ -f "bootstrap/cache/services.php" ]; then
    rm -f bootstrap/cache/services.php
    print_success "Services cache cleared"
fi

# Step 2: Optimize for production
print_status "Step 2: Creating optimized caches..."
$PHP_PATH artisan config:cache
print_success "Configuration cached"

$PHP_PATH artisan route:cache
print_success "Routes cached"

$PHP_PATH artisan view:cache
print_success "Views cached"

# Cache events (Laravel 9+)
if $PHP_PATH artisan list | grep -q "event:cache"; then
    $PHP_PATH artisan event:cache
    print_success "Events cached"
fi

# Step 3: Optimize Composer autoloader
print_status "Step 3: Optimizing Composer autoloader..."
if command -v composer >/dev/null 2>&1; then
    composer dump-autoload --optimize --no-dev
    print_success "Autoloader optimized"
else
    print_warning "Composer not found, skipping autoloader optimization"
fi

# Step 4: Set proper permissions
print_status "Step 4: Setting directory permissions..."
chmod -R 775 storage 2>/dev/null && print_success "Storage permissions set" || print_warning "Could not set storage permissions"
chmod -R 775 bootstrap/cache 2>/dev/null && print_success "Bootstrap cache permissions set" || print_warning "Could not set bootstrap/cache permissions"

# Step 5: Check storage structure
print_status "Step 5: Verifying storage structure..."
directories=(
    "storage/framework/cache"
    "storage/framework/sessions"
    "storage/framework/views"
    "storage/logs"
    "storage/app/public"
)

for dir in "${directories[@]}"; do
    if [ ! -d "$dir" ]; then
        mkdir -p "$dir"
        chmod -R 775 "$dir"
        print_success "Created $dir"
    else
        print_success "$dir exists"
    fi
done

# Step 6: Clear OPcache (if available)
print_status "Step 6: Clearing OPcache..."
if command -v cachetool >/dev/null 2>&1; then
    cachetool opcache:reset
    print_success "OPcache cleared"
else
    print_warning "cachetool not available, OPcache not cleared"
    print_warning "You may need to restart PHP-FPM or wait for OPcache TTL"
fi

# Step 7: Restart queue workers (if using queues)
print_status "Step 7: Restarting queue workers..."
if $PHP_PATH artisan queue:restart 2>/dev/null; then
    print_success "Queue workers signaled to restart"
else
    print_warning "No queue workers running or queue:restart not available"
fi

# Step 8: Verify .env settings
print_status "Step 8: Verifying environment configuration..."
if [ -f ".env" ]; then
    # Check critical production settings
    if grep -q "APP_ENV=production" .env; then
        print_success "APP_ENV is set to production"
    else
        print_warning "APP_ENV is NOT set to production"
    fi
    
    if grep -q "APP_DEBUG=false" .env; then
        print_success "APP_DEBUG is set to false"
    else
        print_warning "APP_DEBUG is NOT set to false (security risk!)"
    fi
    
    if grep -q "APP_KEY=base64:" .env; then
        print_success "APP_KEY is set"
    else
        print_error "APP_KEY is NOT set! Run: php artisan key:generate"
    fi
else
    print_error ".env file not found!"
fi

# Step 9: Check Laravel version
print_status "Step 9: Application information..."
$PHP_PATH artisan --version

# Step 10: Generate optimization report
echo ""
echo -e "${GREEN}"
echo "╔═══════════════════════════════════════════════════════╗"
echo "║         Optimization Completed Successfully!         ║"
echo "╚═══════════════════════════════════════════════════════╝"
echo -e "${NC}"
echo ""

print_status "Optimization Summary:"
echo "  • All caches cleared and rebuilt"
echo "  • Autoloader optimized"
echo "  • Permissions verified"
echo "  • Storage structure verified"
echo ""

print_status "Performance Tips:"
echo "  1. Enable OPcache in your PHP configuration"
echo "  2. Use Redis or Memcached for cache/session storage"
echo "  3. Enable HTTP/2 in your web server"
echo "  4. Use a CDN for static assets"
echo "  5. Optimize your database queries"
echo "  6. Enable compression (gzip/brotli)"
echo ""

print_status "Next Steps:"
echo "  1. Test your application thoroughly"
echo "  2. Monitor error logs: storage/logs/laravel.log"
echo "  3. Run: php artisan optimize (combines all optimization steps)"
echo "  4. Set up monitoring and performance tracking"
echo ""

print_success "Your Laravel application is optimized for production!"

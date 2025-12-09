#!/bin/bash

#############################################
# Quick Laravel Commands for Hostinger
# Run individual commands quickly
#############################################

# Configuration - UPDATE THIS
PHP_PATH="php"

show_help() {
    echo "Quick Laravel Commands for Hostinger"
    echo ""
    echo "Usage: ./quick-commands.sh [command]"
    echo ""
    echo "Commands:"
    echo "  clear       - Clear all caches"
    echo "  cache       - Build production caches"
    echo "  migrate     - Run database migrations"
    echo "  rollback    - Rollback last migration"
    echo "  down        - Enable maintenance mode"
    echo "  up          - Disable maintenance mode"
    echo "  logs        - View latest Laravel logs"
    echo "  optimize    - Optimize for production"
    echo "  permissions - Fix storage permissions"
    echo "  status      - Check Laravel status"
    echo "  version     - Show Laravel version"
    echo ""
}

case "$1" in
    clear)
        echo "Clearing all caches..."
        $PHP_PATH artisan cache:clear
        $PHP_PATH artisan config:clear
        $PHP_PATH artisan route:clear
        $PHP_PATH artisan view:clear
        echo "All caches cleared!"
        ;;
    cache)
        echo "Building production caches..."
        $PHP_PATH artisan config:cache
        $PHP_PATH artisan route:cache
        $PHP_PATH artisan view:cache
        echo "Production caches built!"
        ;;
    migrate)
        echo "Running migrations..."
        $PHP_PATH artisan migrate --force
        echo "Migrations completed!"
        ;;
    rollback)
        echo "Rolling back last migration..."
        $PHP_PATH artisan migrate:rollback
        echo "Rollback completed!"
        ;;
    down)
        echo "Enabling maintenance mode..."
        $PHP_PATH artisan down --refresh=15
        echo "Site is now in maintenance mode"
        ;;
    up)
        echo "Disabling maintenance mode..."
        $PHP_PATH artisan up
        echo "Site is now live!"
        ;;
    logs)
        echo "Latest Laravel logs:"
        echo "===================="
        tail -100 storage/logs/laravel.log
        ;;
    optimize)
        echo "Optimizing for production..."
        $PHP_PATH artisan optimize
        echo "Optimization complete!"
        ;;
    permissions)
        echo "Fixing permissions..."
        chmod -R 755 storage
        chmod -R 755 bootstrap/cache
        echo "Permissions fixed!"
        ;;
    status)
        echo "Laravel Application Status"
        echo "=========================="
        echo "Environment: $(grep APP_ENV .env | cut -d'=' -f2)"
        echo "Debug Mode: $(grep APP_DEBUG .env | cut -d'=' -f2)"
        echo "App URL: $(grep APP_URL .env | cut -d'=' -f2)"
        echo ""
        echo "Checking connections..."
        $PHP_PATH artisan db:monitor 2>/dev/null || echo "DB check not available"
        ;;
    version)
        $PHP_PATH artisan --version
        ;;
    *)
        show_help
        ;;
esac

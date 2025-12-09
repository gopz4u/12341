# Updating Laravel Project on Hostinger Shared Hosting

This guide covers different methods to update your live Laravel project on Hostinger shared web hosting.

## Prerequisites

- Hostinger hosting account with SSH access (recommended) or FTP access
- Laravel project ready for deployment
- Database credentials from Hostinger hPanel

---

## Method 1: Using Git (Recommended)

### Step 1: Enable SSH Access in Hostinger
1. Log in to Hostinger hPanel
2. Go to **Advanced** → **SSH Access**
3. Enable SSH access and note your credentials

### Step 2: Connect via SSH
```bash
ssh u123456789@your-domain.com -p 65002
```

### Step 3: Navigate to your project and pull changes
```bash
cd public_html
# Or if Laravel is in a subdirectory
cd public_html/your-laravel-app

# Pull latest changes
git pull origin main
```

### Step 4: Run necessary commands after update
```bash
# Install/update dependencies (use --no-dev for production)
php composer.phar install --no-dev --optimize-autoloader

# Clear and cache configurations
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations (if any)
php artisan migrate --force

# Clear old cache
php artisan cache:clear
```

---

## Method 2: Using FTP/SFTP

### Step 1: Get FTP Credentials
1. Log in to Hostinger hPanel
2. Go to **Files** → **FTP Accounts**
3. Note your FTP credentials

### Step 2: Use FTP Client (FileZilla, WinSCP, etc.)
- Host: ftp.your-domain.com
- Username: Your FTP username
- Password: Your FTP password
- Port: 21 (FTP) or 22 (SFTP)

### Step 3: Upload Changed Files
1. Connect to your server
2. Navigate to `public_html` or your Laravel directory
3. Upload only the changed files (avoid uploading `vendor/` and `node_modules/`)

---

## Method 3: Using Hostinger File Manager

1. Log in to Hostinger hPanel
2. Go to **Files** → **File Manager**
3. Navigate to `public_html`
4. Upload your updated files (can upload ZIP and extract)

---

## Laravel Directory Structure for Shared Hosting

On shared hosting, Laravel needs special setup:

### Option A: Laravel in public_html (Recommended)
```
public_html/
├── app/
├── bootstrap/
├── config/
├── database/
├── public/          # Contents moved to public_html root
│   ├── index.php   # Modified to point to correct paths
│   ├── .htaccess
│   └── assets/
├── resources/
├── routes/
├── storage/
├── vendor/
├── .env
└── ...
```

### Option B: Laravel above public_html
```
/home/username/
├── laravel-app/     # Laravel files (not web accessible)
│   ├── app/
│   ├── bootstrap/
│   ├── config/
│   └── ...
└── public_html/     # Only public files
    ├── index.php    # Modified to point to ../laravel-app
    ├── .htaccess
    └── assets/
```

---

## Modified index.php for Shared Hosting

If your Laravel core files are in a different location than public_html:

```php
<?php

use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

// Determine if the application is in maintenance mode...
if (file_exists($maintenance = __DIR__.'/../laravel-app/storage/framework/maintenance.php')) {
    require $maintenance;
}

// Register the Composer autoloader...
require __DIR__.'/../laravel-app/vendor/autoload.php';

// Bootstrap Laravel and handle the request...
(require_once __DIR__.'/../laravel-app/bootstrap/app.php')
    ->handleRequest(Request::capture());
```

---

## .htaccess for Laravel on Shared Hosting

Create/update `.htaccess` in your public directory:

```apache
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
```

---

## Environment Configuration (.env)

Make sure your `.env` file has production settings:

```env
APP_NAME="Your App Name"
APP_ENV=production
APP_KEY=base64:your-app-key-here
APP_DEBUG=false
APP_URL=https://your-domain.com

LOG_CHANNEL=stack
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=u123456789_database
DB_USERNAME=u123456789_user
DB_PASSWORD=your_password

CACHE_DRIVER=file
QUEUE_CONNECTION=sync
SESSION_DRIVER=file
```

---

## Post-Update Checklist

After each update, run these commands via SSH:

```bash
# 1. Clear all caches
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear

# 2. Rebuild caches for production
php artisan config:cache
php artisan route:cache
php artisan view:cache

# 3. Run migrations if needed
php artisan migrate --force

# 4. Restart queue workers if using queues
php artisan queue:restart

# 5. Set correct permissions
chmod -R 755 storage
chmod -R 755 bootstrap/cache
```

---

## Common Issues & Solutions

### Issue 1: 500 Internal Server Error
- Check `storage/logs/laravel.log` for errors
- Ensure storage folder has write permissions: `chmod -R 775 storage`
- Check `.htaccess` file is correct

### Issue 2: Composer Memory Limit
```bash
php -d memory_limit=-1 composer.phar install --no-dev
```

### Issue 3: Missing PHP Extensions
Check with Hostinger support or hPanel for:
- php-mbstring
- php-xml
- php-bcmath
- php-json
- php-tokenizer

### Issue 4: Storage Link Not Working
```bash
# Create symbolic link manually
ln -s ../storage/app/public public/storage
```

### Issue 5: Session/Cache Issues
```bash
php artisan config:clear
php artisan cache:clear
rm -rf bootstrap/cache/*.php
php artisan optimize
```

---

## Automated Deployment Script

Create a `deploy.sh` script on your server:

```bash
#!/bin/bash

# Navigate to project directory
cd /home/username/public_html

# Pull latest changes
git pull origin main

# Install dependencies
php composer.phar install --no-dev --optimize-autoloader

# Run migrations
php artisan migrate --force

# Clear and rebuild caches
php artisan cache:clear
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Set permissions
chmod -R 755 storage
chmod -R 755 bootstrap/cache

echo "Deployment completed successfully!"
```

Make it executable:
```bash
chmod +x deploy.sh
```

Run deployment:
```bash
./deploy.sh
```

---

## Using Hostinger's Built-in Git Deployment

1. Go to hPanel → **Advanced** → **Git**
2. Connect your repository
3. Set up auto-deployment on push (if available)

---

## Quick Reference Commands

| Task | Command |
|------|---------|
| Clear all cache | `php artisan optimize:clear` |
| Cache for production | `php artisan optimize` |
| Run migrations | `php artisan migrate --force` |
| Rollback migration | `php artisan migrate:rollback` |
| Check Laravel version | `php artisan --version` |
| Check routes | `php artisan route:list` |
| Create storage link | `php artisan storage:link` |

---

## Need Help?

- [Laravel Documentation](https://laravel.com/docs)
- [Hostinger Knowledge Base](https://support.hostinger.com)
- [Hostinger SSH Tutorial](https://support.hostinger.com/en/articles/1583245-how-to-use-ssh)

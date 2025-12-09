# Laravel Deployment Guide for Hostinger Shared Hosting

This guide will help you update and deploy your Laravel project to Hostinger's shared hosting environment.

## Prerequisites

- Active Hostinger shared hosting account
- SSH access enabled (if available) or FTP credentials
- Laravel project with Git repository
- PHP version compatible with your Laravel version

## Deployment Methods

### Method 1: Git Deployment (Recommended if SSH is available)

#### Initial Setup

1. **Enable SSH in Hostinger Panel**
   - Log into your Hostinger control panel
   - Navigate to Advanced → SSH Access
   - Enable SSH and note your credentials

2. **Connect to your server**
   ```bash
   ssh username@your-domain.com -p 65002
   ```
   (Port may vary - check Hostinger panel)

3. **Navigate to your web root**
   ```bash
   cd domains/your-domain.com/public_html
   # Or for subdomains:
   # cd domains/subdomain.your-domain.com/public_html
   ```

4. **Clone your repository (first time only)**
   ```bash
   git clone https://github.com/your-username/your-repo.git .
   ```

#### Updating Your Live Site

1. **SSH into your server**
   ```bash
   ssh username@your-domain.com -p 65002
   ```

2. **Navigate to your project directory**
   ```bash
   cd domains/your-domain.com/public_html
   ```

3. **Run the update script** (see deployment scripts below)
   ```bash
   bash deploy.sh
   ```

### Method 2: FTP Deployment (For Basic Shared Hosting)

#### Using FTP to Update Files

1. **Connect via FTP**
   - Host: ftp.your-domain.com
   - Username: (from Hostinger panel)
   - Password: (from Hostinger panel)
   - Port: 21

2. **Upload files to correct location**
   ```
   Local Laravel Project Structure → Hostinger Structure:
   
   /your-laravel-project/public/*   → /domains/your-domain.com/public_html/*
   /your-laravel-project/app/       → /domains/your-domain.com/laravel/app/
   /your-laravel-project/bootstrap/ → /domains/your-domain.com/laravel/bootstrap/
   /your-laravel-project/config/    → /domains/your-domain.com/laravel/config/
   /your-laravel-project/database/  → /domains/your-domain.com/laravel/database/
   /your-laravel-project/resources/ → /domains/your-domain.com/laravel/resources/
   /your-laravel-project/routes/    → /domains/your-domain.com/laravel/routes/
   /your-laravel-project/storage/   → /domains/your-domain.com/laravel/storage/
   /your-laravel-project/vendor/    → /domains/your-domain.com/laravel/vendor/
   ```

3. **Update index.php** (see configuration section below)

## Directory Structure on Hostinger

```
domains/your-domain.com/
├── public_html/              # Web accessible folder (Laravel's public/ contents)
│   ├── index.php            # Modified to point to Laravel
│   ├── .htaccess
│   ├── css/
│   ├── js/
│   └── images/
└── laravel/                  # Laravel application (not web accessible)
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    ├── resources/
    ├── routes/
    ├── storage/
    ├── vendor/
    ├── .env
    ├── artisan
    └── composer.json
```

## Configuration Files

### 1. Update public_html/index.php

The `index.php` in your `public_html` folder should be modified to point to your Laravel installation:

```php
<?php

use Illuminate\Contracts\Http\Kernel;
use Illuminate\Http\Request;

define('LARAVEL_START', microtime(true));

// Update these paths to point to your Laravel installation
require __DIR__.'/../laravel/vendor/autoload.php';

$app = require_once __DIR__.'/../laravel/bootstrap/app.php';

$kernel = $app->make(Kernel::class);

$response = $kernel->handle(
    $request = Request::capture()
)->send();

$kernel->terminate($request, $response);
```

### 2. .htaccess in public_html

```apache
<IfModule mod_rewrite.c>
    RewriteEngine On
    
    # Redirect to HTTPS (optional but recommended)
    RewriteCond %{HTTPS} off
    RewriteRule ^(.*)$ https://%{HTTP_HOST}%{REQUEST_URI} [L,R=301]
    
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

# PHP settings (adjust as needed)
<IfModule mod_php7.c>
    php_value upload_max_filesize 128M
    php_value post_max_size 128M
    php_value max_execution_time 300
    php_value max_input_time 300
</IfModule>
```

### 3. Environment Configuration (.env)

Update your `.env` file with production settings:

```env
APP_NAME="Your App Name"
APP_ENV=production
APP_KEY=base64:your-generated-key
APP_DEBUG=false
APP_URL=https://your-domain.com

LOG_CHANNEL=stack
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=localhost  # Usually localhost for Hostinger
DB_PORT=3306
DB_DATABASE=your_database_name
DB_USERNAME=your_database_user
DB_PASSWORD=your_database_password

# Cache and Session
CACHE_DRIVER=file
FILESYSTEM_DISK=local
QUEUE_CONNECTION=database
SESSION_DRIVER=file
SESSION_LIFETIME=120

# Mail settings (if using)
MAIL_MAILER=smtp
MAIL_HOST=smtp.hostinger.com
MAIL_PORT=587
MAIL_USERNAME=your-email@your-domain.com
MAIL_PASSWORD=your-email-password
MAIL_ENCRYPTION=tls
MAIL_FROM_ADDRESS=your-email@your-domain.com
MAIL_FROM_NAME="${APP_NAME}"
```

## Storage Permissions

Make sure storage and cache directories are writable:

```bash
cd /domains/your-domain.com/laravel
chmod -R 775 storage bootstrap/cache
chown -R $USER:$USER storage bootstrap/cache
```

## Database Setup

1. **Create database in Hostinger Panel**
   - Go to Databases → MySQL Databases
   - Create new database
   - Create database user and assign to database
   - Note credentials for .env file

2. **Run migrations via SSH**
   ```bash
   cd /domains/your-domain.com/laravel
   php artisan migrate --force
   ```

## Optimization Commands

After deploying, run these optimization commands:

```bash
cd /domains/your-domain.com/laravel

# Clear all caches
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear

# Cache configuration and routes for production
php artisan config:cache
php artisan route:cache
php artisan view:cache

# If using Laravel 9+
php artisan event:cache

# Optimize composer autoloader
composer install --optimize-autoloader --no-dev
```

## Common Issues and Solutions

### Issue 1: 500 Internal Server Error

**Solutions:**
- Check storage permissions (775 or 777)
- Verify .env file exists and is configured correctly
- Check PHP version compatibility
- Review error logs in Hostinger panel

### Issue 2: "The stream or file could not be opened"

**Solution:**
```bash
chmod -R 775 storage
chmod -R 775 bootstrap/cache
```

### Issue 3: Symbolic Links Not Working

Hostinger shared hosting may not support `php artisan storage:link`. Manual solution:

1. Upload files to `storage/app/public`
2. Access them via URL: `https://your-domain.com/storage/filename.jpg`
3. Update your `.htaccess` if needed

### Issue 4: Composer Install Fails

If you can't run composer on shared hosting:
1. Run `composer install --no-dev` locally
2. Upload the entire `vendor` directory via FTP
3. Make sure to exclude `vendor` from `.gitignore` temporarily or use deployment script

## Security Checklist

- [ ] `APP_DEBUG=false` in production .env
- [ ] Strong `APP_KEY` generated
- [ ] Database credentials secure
- [ ] `.env` file is NOT in public_html
- [ ] `storage` and `bootstrap/cache` are writable
- [ ] HTTPS enabled (SSL certificate installed)
- [ ] Directory browsing disabled
- [ ] Error reporting disabled in production

## Deployment Checklist

Before each deployment:

- [ ] Test locally with `APP_ENV=production` and `APP_DEBUG=false`
- [ ] Run tests: `php artisan test`
- [ ] Backup database
- [ ] Backup current files
- [ ] Update code (git pull or FTP upload)
- [ ] Run `composer install --no-dev --optimize-autoloader`
- [ ] Run `php artisan migrate --force`
- [ ] Clear caches
- [ ] Cache config and routes
- [ ] Test the live site
- [ ] Check error logs

## Helpful Resources

- [Laravel Deployment Documentation](https://laravel.com/docs/deployment)
- [Hostinger PHP Version Selector](https://www.hostinger.com/tutorials/how-to-change-php-version)
- [Hostinger SSH Access](https://www.hostinger.com/tutorials/how-to-use-ssh)

## Contact & Support

If you encounter issues specific to Hostinger, contact their 24/7 support:
- Live Chat in Hostinger Panel
- Support Ticket System
- Knowledge Base: https://support.hostinger.com

# Laravel Deployment Guide for Hostinger Shared Hosting

This guide will help you deploy and update your Laravel application on Hostinger shared hosting.

## Prerequisites

1. **SSH Access**: Enable SSH access in your Hostinger control panel (hPanel)
2. **PHP Version**: Ensure PHP 7.4+ is enabled (check in hPanel)
3. **Composer**: Should be available via SSH
4. **Database**: MySQL database created in hPanel

## Hostinger Shared Hosting Structure

Hostinger shared hosting typically uses this structure:
```
/domains/your-domain.com/
├── public_html/          # Web root (maps to Laravel's public folder)
├── private_html/         # Private files
└── logs/                 # Log files
```

## Deployment Methods

### Method 1: SSH/RSYNC Deployment (Recommended)

**Advantages:**
- Fast and efficient
- Preserves file permissions
- Can run artisan commands automatically

**Steps:**

1. **Configure the deployment script:**
   ```bash
   # Edit deploy-hostinger.sh
   REMOTE_HOST="your-domain.com"
   REMOTE_USER="your-username"
   REMOTE_PATH="/domains/your-domain.com/public_html"
   ```

2. **Set up SSH key (optional but recommended):**
   ```bash
   ssh-keygen -t rsa -b 4096
   ssh-copy-id your-username@your-domain.com
   ```

3. **Run the deployment script:**
   ```bash
   chmod +x deploy-hostinger.sh
   ./deploy-hostinger.sh
   ```

### Method 2: FTP/SFTP Deployment

**Use when:**
- SSH access is not available
- You prefer GUI tools like FileZilla

**Steps:**

1. **Configure FTP credentials:**
   - Get FTP details from Hostinger hPanel
   - Update `deploy-hostinger-ftp.sh` with your credentials

2. **Run FTP deployment:**
   ```bash
   chmod +x deploy-hostinger-ftp.sh
   ./deploy-hostinger-ftp.sh
   ```

3. **Manual steps after FTP upload:**
   - Connect via SSH
   - Set permissions: `chmod -R 755 storage bootstrap/cache`
   - Run migrations: `php artisan migrate --force`
   - Clear cache: `php artisan config:clear && php artisan cache:clear`

### Method 3: Manual Deployment via File Manager

**Steps:**

1. **Prepare your files:**
   - Remove `.env`, `node_modules`, `.git` folders
   - Build assets: `npm run build` (if applicable)

2. **Upload via File Manager:**
   - Log into Hostinger hPanel
   - Go to File Manager
   - Upload files to `/public_html/`

3. **Configure via SSH:**
   ```bash
   cd /domains/your-domain.com/public_html
   chmod -R 755 storage bootstrap/cache
   php artisan migrate --force
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache
   ```

## Laravel Configuration for Hostinger

### 1. Directory Structure Setup

For shared hosting, you have two options:

#### Option A: Standard Laravel Structure (Recommended)
```
/domains/your-domain.com/public_html/
├── app/
├── bootstrap/
├── config/
├── database/
├── public/          # This is your actual web root
├── resources/
├── routes/
├── storage/
├── vendor/
├── .env
├── artisan
└── composer.json
```

**Update `.htaccess` in public_html:**
```apache
<IfModule mod_rewrite.c>
    RewriteEngine On
    RewriteRule ^(.*)$ public/$1 [L]
</IfModule>
```

#### Option B: Move Public Folder Contents
Move contents of `public/` folder to `public_html/` and update paths:

1. Move `public/index.php` to `public_html/index.php`
2. Update paths in `index.php`:
   ```php
   require __DIR__.'/../vendor/autoload.php';
   $app = require_once __DIR__.'/../bootstrap/app.php';
   ```

### 2. Environment Configuration

Create/update `.env` file on server:

```env
APP_NAME="Your App Name"
APP_ENV=production
APP_KEY=base64:your-generated-key
APP_DEBUG=false
APP_URL=https://your-domain.com

LOG_CHANNEL=stack
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=your_database_name
DB_USERNAME=your_database_user
DB_PASSWORD=your_database_password

# Get these from Hostinger hPanel
MAIL_MAILER=smtp
MAIL_HOST=smtp.hostinger.com
MAIL_PORT=465
MAIL_USERNAME=your-email@your-domain.com
MAIL_PASSWORD=your-email-password
MAIL_ENCRYPTION=ssl
MAIL_FROM_ADDRESS=noreply@your-domain.com
```

**Generate APP_KEY:**
```bash
php artisan key:generate
```

### 3. File Permissions

Set proper permissions via SSH:
```bash
cd /domains/your-domain.com/public_html

# Storage and cache directories
chmod -R 755 storage
chmod -R 755 bootstrap/cache

# Make storage writable
chmod -R 775 storage
chmod -R 775 bootstrap/cache
```

### 4. Database Setup

1. **Create database in hPanel:**
   - Go to Databases → MySQL Databases
   - Create new database and user
   - Note down credentials

2. **Run migrations:**
   ```bash
   php artisan migrate --force
   ```

3. **Seed database (if needed):**
   ```bash
   php artisan db:seed --force
   ```

## Post-Deployment Checklist

- [ ] `.env` file configured with production values
- [ ] `APP_DEBUG=false` in production
- [ ] `APP_KEY` generated
- [ ] Database migrations run successfully
- [ ] File permissions set correctly (storage, bootstrap/cache)
- [ ] Cache cleared and rebuilt
- [ ] Routes cached for production
- [ ] Config cached for production
- [ ] Views cached for production
- [ ] SSL certificate installed (if using HTTPS)
- [ ] Test all major application features

## Updating Your Laravel Application

### Quick Update Process

1. **Pull latest changes:**
   ```bash
   git pull origin main
   ```

2. **Update dependencies:**
   ```bash
   composer install --no-dev --optimize-autoloader
   npm install && npm run build  # if using frontend assets
   ```

3. **Run deployment script:**
   ```bash
   ./deploy-hostinger.sh
   ```

### Manual Update Steps

1. **Via SSH:**
   ```bash
   cd /domains/your-domain.com/public_html
   
   # Pull changes (if using git)
   git pull origin main
   
   # Update dependencies
   composer install --no-dev --optimize-autoloader
   
   # Run migrations
   php artisan migrate --force
   
   # Clear and rebuild cache
   php artisan config:clear
   php artisan cache:clear
   php artisan route:clear
   php artisan view:clear
   
   # Rebuild cache
   php artisan config:cache
   php artisan route:cache
   php artisan view:cache
   ```

## Troubleshooting

### Common Issues

1. **500 Internal Server Error:**
   - Check file permissions
   - Verify `.env` file exists and is configured
   - Check `storage/logs/laravel.log` for errors
   - Ensure `APP_KEY` is set

2. **Permission Denied:**
   ```bash
   chmod -R 755 storage bootstrap/cache
   chmod -R 775 storage/logs storage/framework
   ```

3. **Database Connection Error:**
   - Verify database credentials in `.env`
   - Check database host (usually `localhost` on shared hosting)
   - Ensure database user has proper permissions

4. **Composer Not Found:**
   ```bash
   # Use full path or install composer globally
   /usr/local/bin/composer install
   ```

5. **Memory Limit Issues:**
   - Increase PHP memory limit in `.htaccess`:
     ```apache
     php_value memory_limit 256M
     ```

### Useful Commands

```bash
# Check Laravel version
php artisan --version

# Check PHP version
php -v

# Check disk space
df -h

# View recent logs
tail -f storage/logs/laravel.log

# Test database connection
php artisan tinker
>>> DB::connection()->getPdo();
```

## Security Best Practices

1. **Never commit `.env` file** - Keep it in `.gitignore`
2. **Set `APP_DEBUG=false`** in production
3. **Use strong `APP_KEY`** - Generate with `php artisan key:generate`
4. **Set proper file permissions** - Don't use 777
5. **Keep Laravel updated** - Regularly update dependencies
6. **Use HTTPS** - Install SSL certificate
7. **Protect sensitive directories** - Use `.htaccess` rules

## Additional Resources

- [Laravel Deployment Documentation](https://laravel.com/docs/deployment)
- [Hostinger Knowledge Base](https://www.hostinger.com/tutorials)
- [Laravel Optimization Guide](https://laravel.com/docs/optimization)

## Support

If you encounter issues:
1. Check Laravel logs: `storage/logs/laravel.log`
2. Check Hostinger error logs in hPanel
3. Contact Hostinger support for server-related issues
4. Check Laravel community forums

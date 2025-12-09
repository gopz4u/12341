# Laravel to Hostinger Deployment Checklist

Use this checklist to ensure a smooth deployment of your Laravel application to Hostinger shared hosting.

## Pre-Deployment (Local Environment)

### Code Preparation
- [ ] All changes committed to Git
- [ ] Code tested locally with `APP_ENV=production` and `APP_DEBUG=false`
- [ ] All tests passing: `php artisan test`
- [ ] No security vulnerabilities: `composer audit`
- [ ] Dependencies updated: `composer update`
- [ ] Database migrations created and tested
- [ ] Seeders prepared (if needed)
- [ ] API routes documented
- [ ] Frontend assets compiled: `npm run build`
- [ ] `.env.example` updated with all required variables

### Repository
- [ ] Repository pushed to GitHub/GitLab/Bitbucket
- [ ] README updated with deployment notes
- [ ] `.gitignore` properly configured (excludes `.env`, `vendor`, `node_modules`)
- [ ] Sensitive data not committed
- [ ] Tag release version (optional): `git tag v1.0.0`

## Hostinger Setup

### Account Configuration
- [ ] Hostinger account active
- [ ] Domain configured and pointing to Hostinger
- [ ] SSL certificate installed (free Let's Encrypt)
- [ ] DNS propagated (check at https://dnschecker.org)
- [ ] PHP version selected (8.0+ recommended)
  - Path: Advanced → PHP Configuration
  - Set `memory_limit`: 256M
  - Set `max_execution_time`: 300
  - Set `upload_max_filesize`: 128M

### Database Setup
- [ ] MySQL database created
  - Path: Databases → MySQL Databases → Create Database
- [ ] Database user created and assigned
- [ ] Database credentials noted:
  - Database name: `u________`
  - Username: `u________`
  - Password: `________`
  - Host: `localhost`
- [ ] Database accessible via phpMyAdmin

### SSH Access (If Available)
- [ ] SSH enabled in Hostinger panel
  - Path: Advanced → SSH Access
- [ ] SSH credentials noted:
  - Username: `________`
  - Port: `______` (usually 65002)
  - Host: `________`
- [ ] SSH connection tested: `ssh user@host -p port`

## Deployment Process

### File Upload

#### Option A: Git/SSH Method
- [ ] Connected to server via SSH
- [ ] Navigated to web directory: `cd domains/your-domain.com/`
- [ ] Cloned repository: `git clone [repo-url] laravel`
- [ ] Uploaded `deploy.sh` script
- [ ] Made script executable: `chmod +x deploy.sh`

#### Option B: FTP Method
- [ ] Ran `deploy-ftp.sh` locally
- [ ] Connected to Hostinger via FTP
  - Host: `ftp.your-domain.com`
  - Port: 21
  - Username: `________`
  - Password: `________`
- [ ] Uploaded `public_html/*` to `/domains/your-domain.com/public_html/`
- [ ] Uploaded `laravel/*` to `/domains/your-domain.com/laravel/`
- [ ] Verified all files uploaded successfully

### Directory Structure
- [ ] Confirmed directory structure:
  ```
  /domains/your-domain.com/
  ├── public_html/
  │   ├── index.php
  │   ├── .htaccess
  │   └── [assets]
  └── laravel/
      ├── app/
      ├── bootstrap/
      ├── config/
      └── [Laravel files]
  ```

### Configuration Files

#### index.php in public_html
- [ ] `index.php` uploaded to `public_html/`
- [ ] Verified paths point to `../laravel/`:
  - `require __DIR__.'/../laravel/vendor/autoload.php';`
  - `$app = require_once __DIR__.'/../laravel/bootstrap/app.php';`

#### .htaccess in public_html
- [ ] `.htaccess` uploaded to `public_html/`
- [ ] Rewrite rules configured
- [ ] HTTPS redirect enabled (optional)
- [ ] Directory browsing disabled

#### .env Configuration
- [ ] `.env` file created in `/laravel/` directory
- [ ] **Critical Settings Configured:**
  - [ ] `APP_NAME="Your App Name"`
  - [ ] `APP_ENV=production`
  - [ ] `APP_KEY=base64:________________` (generated)
  - [ ] `APP_DEBUG=false` ⚠️ IMPORTANT!
  - [ ] `APP_URL=https://your-domain.com`
  
- [ ] **Database Settings:**
  - [ ] `DB_CONNECTION=mysql`
  - [ ] `DB_HOST=localhost`
  - [ ] `DB_PORT=3306`
  - [ ] `DB_DATABASE=u________`
  - [ ] `DB_USERNAME=u________`
  - [ ] `DB_PASSWORD=________`

- [ ] **Cache & Session:**
  - [ ] `CACHE_DRIVER=file`
  - [ ] `SESSION_DRIVER=file`
  - [ ] `QUEUE_CONNECTION=sync` or `database`

- [ ] **Mail Configuration** (if using):
  - [ ] `MAIL_MAILER=smtp`
  - [ ] `MAIL_HOST=smtp.hostinger.com`
  - [ ] `MAIL_PORT=587`
  - [ ] `MAIL_USERNAME=________`
  - [ ] `MAIL_PASSWORD=________`
  - [ ] `MAIL_ENCRYPTION=tls`
  - [ ] `MAIL_FROM_ADDRESS=________`

### File Permissions
- [ ] Storage directory permissions set
  - Via SSH: `chmod -R 775 storage`
  - Via File Manager: Right-click → Permissions → 775
- [ ] Bootstrap cache permissions set
  - Via SSH: `chmod -R 775 bootstrap/cache`
  - Via File Manager: Right-click → Permissions → 775
- [ ] Ownership set correctly (if SSH available):
  - `chown -R $USER:$USER storage bootstrap/cache`

### Composer Dependencies
- [ ] Composer dependencies installed
  - Via SSH: `composer install --no-dev --optimize-autoloader`
  - Or vendor folder uploaded via FTP
- [ ] Autoloader optimized

### Application Key
- [ ] APP_KEY generated
  - Via SSH: `php artisan key:generate`
  - Locally: `php artisan key:generate --show` (copy to .env)
- [ ] Key starts with `base64:`

### Database Migration
- [ ] Migrations run successfully
  - Via SSH: `php artisan migrate --force`
  - Or SQL imported via phpMyAdmin
- [ ] Database tables created
- [ ] Sample data seeded (if applicable): `php artisan db:seed --force`

### Optimization

#### Clear Caches
- [ ] Configuration cache cleared: `php artisan config:clear`
- [ ] Route cache cleared: `php artisan route:clear`
- [ ] View cache cleared: `php artisan view:clear`
- [ ] Application cache cleared: `php artisan cache:clear`

#### Build Caches
- [ ] Configuration cached: `php artisan config:cache`
- [ ] Routes cached: `php artisan route:cache`
- [ ] Views cached: `php artisan view:cache`
- [ ] Events cached: `php artisan event:cache` (Laravel 9+)

#### Additional Optimization
- [ ] Composer autoloader optimized: `composer dump-autoload --optimize`
- [ ] All optimization script run: `bash optimize.sh` or `php artisan optimize`

## Testing & Verification

### Basic Functionality
- [ ] Homepage loads: `https://your-domain.com`
- [ ] HTTPS working (green padlock)
- [ ] No mixed content warnings
- [ ] Favicon displays
- [ ] CSS/JS/Images loading correctly

### Application Testing
- [ ] All main routes accessible
- [ ] Authentication working (login/register/logout)
- [ ] Database queries working
- [ ] Forms submitting correctly
- [ ] File uploads working
- [ ] Email sending working (if configured)
- [ ] API endpoints responding (if applicable)

### Error Checking
- [ ] No PHP errors displayed
- [ ] No 404 errors on existing pages
- [ ] No 500 errors
- [ ] Custom error pages working (404, 500)
- [ ] Error logging working: `storage/logs/laravel.log`

### Performance Check
- [ ] Page load time acceptable (< 3 seconds)
- [ ] Database queries optimized (check debug bar in development)
- [ ] Assets minified and compressed
- [ ] Browser caching working
- [ ] Gzip compression enabled

### Security Verification
- [ ] `APP_DEBUG=false` in production ⚠️
- [ ] `.env` file not web-accessible
- [ ] Directory browsing disabled
- [ ] HTTPS enforced
- [ ] Security headers present (check `.htaccess`)
- [ ] SQL injection protection (use Eloquent/Query Builder)
- [ ] CSRF protection enabled
- [ ] XSS protection enabled

## Post-Deployment

### Documentation
- [ ] Deployment date documented
- [ ] Version/tag recorded
- [ ] Known issues documented
- [ ] Admin credentials stored securely

### Monitoring Setup
- [ ] Error monitoring configured
  - Check logs: `storage/logs/laravel.log`
  - Hostinger error logs reviewed
- [ ] Uptime monitoring (optional)
  - UptimeRobot, Pingdom, etc.
- [ ] Performance monitoring (optional)
  - Laravel Telescope, New Relic, etc.

### Backup
- [ ] Database backup created
  - Via phpMyAdmin: Export → SQL
  - Via SSH: `mysqldump -u user -p database > backup.sql`
- [ ] File backup created
  - Download via FTP
  - Or create zip via File Manager
- [ ] Backup stored securely off-site

### Team Notification
- [ ] Team notified of deployment
- [ ] Release notes shared
- [ ] Known issues communicated
- [ ] Support team briefed

## Ongoing Maintenance

### Daily
- [ ] Monitor error logs
- [ ] Check application availability

### Weekly  
- [ ] Review error logs for patterns
- [ ] Check disk space usage
- [ ] Monitor site performance

### Monthly
- [ ] Update Laravel and dependencies: `composer update`
- [ ] Review and optimize database
- [ ] Rotate log files
- [ ] Review security updates
- [ ] Test backup restoration

## Rollback Plan

In case of issues:

### Quick Rollback
- [ ] Restore previous file backup
- [ ] Restore previous database backup
- [ ] Clear all caches
- [ ] Test functionality

### Git Rollback (if using SSH)
```bash
cd /domains/your-domain.com/laravel
git log --oneline
git checkout [previous-commit-hash]
php artisan migrate:rollback
php artisan optimize
```

## Troubleshooting Reference

| Issue | Quick Fix |
|-------|-----------|
| 500 Error | Check storage permissions (775), verify .env |
| Blank page | Enable error reporting temporarily to see issue |
| CSS not loading | Check paths in index.php and .htaccess |
| Database error | Verify .env database credentials |
| Routes 404 | Clear route cache: `php artisan route:clear` |
| Views not found | Clear view cache: `php artisan view:clear` |

## Support Contacts

- **Hostinger Support**: 24/7 Live Chat
- **Domain**: `________`
- **Hosting Plan**: `________`
- **SSH Port**: `________`
- **Database Name**: `u________`

## Notes

_Use this space for deployment-specific notes, custom configurations, or important reminders:_

```
Date deployed: __________
Deployed by: __________
Laravel version: __________
PHP version: __________
Notes:
__________________________________________
__________________________________________
__________________________________________
```

---

## Quick Command Reference

```bash
# SSH Commands
ssh user@domain.com -p 65002
cd domains/your-domain.com/laravel

# Deployment
git pull origin main
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize

# Clear Everything
php artisan cache:clear && php artisan config:clear && php artisan route:clear && php artisan view:clear

# Optimize Everything
php artisan config:cache && php artisan route:cache && php artisan view:cache && composer dump-autoload -o

# View Logs
tail -f storage/logs/laravel.log

# Permissions
chmod -R 775 storage bootstrap/cache
```

---

**✅ Deployment Complete!**

Once all items are checked, your Laravel application should be successfully running on Hostinger!

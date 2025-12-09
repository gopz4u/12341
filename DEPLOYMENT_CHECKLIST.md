# Laravel Hostinger Deployment Checklist

Use this checklist to ensure a smooth deployment process.

## Pre-Deployment

### Local Development
- [ ] All code changes committed to version control
- [ ] Tests passing (if applicable)
- [ ] `.env` file NOT committed (check `.gitignore`)
- [ ] Dependencies updated (`composer.json`, `package.json`)
- [ ] Assets built (`npm run build` or `npm run production`)
- [ ] Database migrations tested locally
- [ ] Application tested in production-like environment

### Server Preparation
- [ ] SSH access enabled in Hostinger hPanel
- [ ] PHP version verified (7.4+ recommended)
- [ ] Database created in Hostinger hPanel
- [ ] Database user created with proper permissions
- [ ] FTP credentials noted (if using FTP method)
- [ ] Domain DNS configured correctly

## Deployment

### File Upload
- [ ] Deployment script configured with correct credentials
- [ ] Files uploaded to server
- [ ] `.env` file created on server with production values
- [ ] `.env` file permissions set (644 or 600)
- [ ] Unnecessary files excluded (`.git`, `node_modules`, etc.)

### Configuration
- [ ] `APP_ENV=production` set in `.env`
- [ ] `APP_DEBUG=false` set in `.env`
- [ ] `APP_KEY` generated (`php artisan key:generate`)
- [ ] Database credentials configured correctly
- [ ] Mail configuration set (if using email)
- [ ] `APP_URL` matches your domain

### Permissions
- [ ] Storage directory permissions: `chmod -R 755 storage`
- [ ] Bootstrap cache permissions: `chmod -R 755 bootstrap/cache`
- [ ] Storage logs writable: `chmod -R 775 storage/logs`
- [ ] Storage framework writable: `chmod -R 775 storage/framework`

### Database
- [ ] Migrations run successfully (`php artisan migrate --force`)
- [ ] Seeders run (if applicable): `php artisan db:seed --force`
- [ ] Database connection tested

### Optimization
- [ ] Config cached: `php artisan config:cache`
- [ ] Routes cached: `php artisan route:cache`
- [ ] Views cached: `php artisan view:cache`
- [ ] Autoloader optimized: `composer dump-autoload --optimize`

## Post-Deployment

### Testing
- [ ] Homepage loads correctly
- [ ] All routes accessible
- [ ] Database operations working
- [ ] File uploads working (if applicable)
- [ ] Email sending working (if applicable)
- [ ] Authentication working (if applicable)
- [ ] API endpoints working (if applicable)
- [ ] SSL certificate active (if using HTTPS)
- [ ] No console errors in browser

### Monitoring
- [ ] Error logs checked: `storage/logs/laravel.log`
- [ ] Server logs checked (Hostinger hPanel)
- [ ] Application performance acceptable
- [ ] No memory limit issues

### Security
- [ ] `.env` file not publicly accessible
- [ ] `storage` and `bootstrap/cache` directories protected
- [ ] Sensitive files excluded from public access
- [ ] Strong passwords set for database and admin accounts
- [ ] HTTPS enabled (if applicable)

## Rollback Plan

If something goes wrong:
- [ ] Backup of previous version available
- [ ] Database backup available
- [ ] Know how to restore previous `.env` file
- [ ] Know how to clear cache: `php artisan config:clear && php artisan cache:clear`

## Quick Commands Reference

```bash
# Connect to server
ssh username@your-domain.com

# Navigate to project
cd /domains/your-domain.com/public_html

# Set permissions
chmod -R 755 storage bootstrap/cache
chmod -R 775 storage/logs storage/framework

# Run migrations
php artisan migrate --force

# Clear all cache
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear

# Rebuild cache
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Check logs
tail -f storage/logs/laravel.log

# Check Laravel version
php artisan --version
```

## Notes

- Always backup before deploying
- Test in staging environment first if possible
- Keep deployment scripts updated
- Document any custom configurations
- Monitor application after deployment

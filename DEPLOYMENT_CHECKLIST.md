# Laravel Hostinger Deployment Checklist

Use this checklist to ensure a smooth deployment or update.

## Pre-Deployment

- [ ] **Backup Database**
  - Export database from Hostinger control panel or via phpMyAdmin
  - Save backup file locally

- [ ] **Backup Files**
  - Download current `.env` file from server
  - Backup `storage` folder (especially `storage/app` if it contains user uploads)
  - Note current Laravel version

- [ ] **Test Locally**
  - Run `composer install --no-dev`
  - Test all critical features
  - Run tests if available
  - Check for any errors in logs

- [ ] **Review Changes**
  - Check what files have changed
  - Review database migrations
  - Check for breaking changes in dependencies

## Deployment Steps

- [ ] **Prepare Files**
  - Run `./deploy-hostinger.sh` (first time) or `./update-live.sh` (updates)
  - Verify no errors in output

- [ ] **Upload Files**
  - Upload Laravel files to parent directory of `public_html`
  - Upload `public` folder contents to `public_html`
  - Verify `.htaccess` is in `public_html`

- [ ] **Configure Environment**
  - Ensure `.env` file exists on server
  - Verify database credentials are correct
  - Set `APP_ENV=production`
  - Set `APP_DEBUG=false`
  - Verify `APP_URL` matches your domain

- [ ] **Set Permissions**
  ```bash
  chmod -R 755 storage
  chmod -R 755 bootstrap/cache
  chmod 644 .env
  ```

- [ ] **Run Migrations** (if needed)
  ```bash
  php artisan migrate --force
  ```

- [ ] **Clear and Rebuild Caches**
  ```bash
  php artisan optimize:clear
  php artisan optimize
  ```

## Post-Deployment

- [ ] **Test Application**
  - Visit homepage
  - Test login/authentication
  - Test critical user flows
  - Check for 500 errors
  - Verify assets load correctly

- [ ] **Check Logs**
  - Review `storage/logs/laravel.log` for errors
  - Check Hostinger error logs if issues persist

- [ ] **Verify Environment**
  - Confirm `APP_DEBUG=false` in production
  - Check database connection
  - Verify cache is working

- [ ] **Performance Check**
  - Test page load times
  - Verify caching is enabled
  - Check database queries (if using query logging)

- [ ] **Security Check**
  - Ensure `.env` is not publicly accessible
  - Verify sensitive routes are protected
  - Check for exposed debug information

## Rollback Plan (If Needed)

- [ ] **Restore Backup**
  - Restore database from backup
  - Restore previous file version
  - Restore previous `.env` if changed

- [ ] **Clear Caches**
  ```bash
  php artisan optimize:clear
  ```

## Common Issues & Solutions

### 500 Internal Server Error
- [ ] Check `.env` file exists and is valid
- [ ] Verify file permissions on `storage` and `bootstrap/cache`
- [ ] Check error logs: `storage/logs/laravel.log`
- [ ] Verify `.htaccess` is in `public_html`

### Database Connection Error
- [ ] Verify database credentials in `.env`
- [ ] Check database exists in Hostinger control panel
- [ ] Verify database host (usually `localhost` on shared hosting)
- [ ] Check database user has proper permissions

### Route Not Found (404)
- [ ] Verify `.htaccess` is correct
- [ ] Clear route cache: `php artisan route:clear`
- [ ] Rebuild route cache: `php artisan route:cache`
- [ ] Check `APP_URL` in `.env` matches your domain

### Assets Not Loading
- [ ] Run `php artisan storage:link` if using storage symlinks
- [ ] Verify asset paths are correct
- [ ] Check file permissions on public assets
- [ ] Clear view cache: `php artisan view:clear`

## Quick Commands Reference

```bash
# Full optimization
php artisan optimize

# Clear all caches
php artisan optimize:clear

# Run migrations
php artisan migrate --force

# Generate application key (if needed)
php artisan key:generate

# Create storage link
php artisan storage:link

# Check Laravel version
php artisan --version
```

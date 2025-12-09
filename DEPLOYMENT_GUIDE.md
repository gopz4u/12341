# Laravel Deployment Guide for Hostinger Shared Hosting

This guide will help you deploy and update your Laravel application on Hostinger shared hosting.

## Prerequisites

1. **FTP/SFTP Access** or **File Manager** access to your Hostinger account
2. **SSH Access** (if available on your Hostinger plan)
3. **Database credentials** from Hostinger control panel
4. **Composer** installed locally (for building the project)

## Hostinger Shared Hosting Structure

On Hostinger shared hosting, your Laravel application needs to be structured as follows:

```
public_html/
├── .htaccess          (Laravel's public/.htaccess)
├── index.php          (Laravel's public/index.php)
├── assets/            (CSS, JS, images)
└── ../                (Parent directory - outside public_html)
    ├── app/
    ├── bootstrap/
    ├── config/
    ├── database/
    ├── resources/
    ├── routes/
    ├── storage/
    ├── vendor/
    ├── .env
    └── artisan
```

**Important**: For security, Laravel files should be outside `public_html`. Only the `public` folder contents should be in `public_html`.

## Step-by-Step Deployment Process

### 1. Prepare Your Local Laravel Project

```bash
# Install/update dependencies
composer install --no-dev --optimize-autoloader

# Generate optimized autoload files
composer dump-autoload --optimize

# Clear and cache configuration
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

### 2. Update Environment Configuration

1. Copy `.env.example` to `.env` on the server (if not exists)
2. Update the following in `.env`:

```env
APP_ENV=production
APP_DEBUG=false
APP_URL=https://yourdomain.com

DB_CONNECTION=mysql
DB_HOST=localhost
DB_PORT=3306
DB_DATABASE=your_database_name
DB_USERNAME=your_database_user
DB_PASSWORD=your_database_password
```

### 3. Upload Files to Hostinger

**Option A: Using FTP/SFTP Client**
- Upload all files except `public` folder to the parent directory of `public_html`
- Upload contents of `public` folder to `public_html`

**Option B: Using Hostinger File Manager**
- Use the web-based file manager to upload files
- Extract ZIP files if needed

**Option C: Using Git (if SSH access available)**
- Clone your repository
- Run deployment script

### 4. Set Permissions

Set proper permissions on the server:

```bash
chmod -R 755 storage
chmod -R 755 bootstrap/cache
chmod 644 .env
```

### 5. Run Migrations and Seeders (if needed)

If you have SSH access:

```bash
cd /path/to/your/laravel/project
php artisan migrate --force
php artisan db:seed --force  # Optional
```

If you don't have SSH access, you may need to:
- Use Hostinger's database management tools
- Or create a temporary route to run migrations (remove after use!)

### 6. Clear Caches

```bash
php artisan config:clear
php artisan cache:clear
php artisan route:clear
php artisan view:clear
php artisan optimize:clear
```

Then rebuild caches:

```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

## Updating an Existing Laravel Project

### Quick Update Process

1. **Backup First!**
   - Backup your database
   - Backup your `.env` file
   - Backup your `storage` folder

2. **Upload New Files**
   - Upload changed files via FTP/SFTP
   - Or pull latest changes via Git

3. **Update Dependencies**
   ```bash
   composer install --no-dev --optimize-autoloader
   ```

4. **Run Migrations** (if database changes)
   ```bash
   php artisan migrate --force
   ```

5. **Clear and Rebuild Caches**
   ```bash
   php artisan optimize:clear
   php artisan optimize
   ```

## Important Notes for Hostinger

1. **PHP Version**: Ensure your Hostinger account uses PHP 7.4+ (Laravel 8+) or PHP 8.0+ (Laravel 9+)
2. **Memory Limit**: May need to increase in `.htaccess` or `php.ini`
3. **File Upload Size**: Check Hostinger limits for large file uploads
4. **Cron Jobs**: Set up via Hostinger control panel for scheduled tasks
5. **SSL Certificate**: Enable via Hostinger control panel

## Troubleshooting

### 500 Internal Server Error
- Check `.env` file exists and is configured correctly
- Verify file permissions on `storage` and `bootstrap/cache`
- Check error logs in Hostinger control panel

### Database Connection Error
- Verify database credentials in `.env`
- Ensure database exists in Hostinger control panel
- Check if database host is `localhost` (common on shared hosting)

### Route Not Found
- Ensure `.htaccess` is in `public_html`
- Verify `APP_URL` in `.env` matches your domain
- Clear route cache: `php artisan route:clear`

## Security Checklist

- [ ] `APP_DEBUG=false` in production
- [ ] Strong `APP_KEY` generated
- [ ] Database credentials are secure
- [ ] `.env` file is not publicly accessible
- [ ] `storage` and `bootstrap/cache` have correct permissions
- [ ] Remove any test/debug routes before going live

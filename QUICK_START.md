# Quick Start Guide - Deploy Laravel to Hostinger

This is a quick reference guide for deploying your Laravel application to Hostinger shared hosting.

## 🚀 Quick Deployment Steps

### Option A: Using Git/SSH (Recommended)

1. **Enable SSH in Hostinger**
   - Login to Hostinger → Advanced → SSH Access
   - Enable SSH and note the port (usually 65002)

2. **Connect to Server**
   ```bash
   ssh username@your-domain.com -p 65002
   ```

3. **Navigate to web directory**
   ```bash
   cd domains/your-domain.com/public_html
   ```

4. **Clone your repository**
   ```bash
   git clone https://github.com/your-username/your-repo.git laravel
   ```

5. **Run deployment script**
   ```bash
   cd laravel
   bash deploy.sh
   ```

### Option B: Using FTP

1. **Prepare deployment package locally**
   ```bash
   bash deploy-ftp.sh
   ```

2. **Connect via FTP**
   - Host: `ftp.your-domain.com`
   - Port: `21`
   - Use credentials from Hostinger panel

3. **Upload files**
   - Upload `public_html/*` to `/domains/your-domain.com/public_html/`
   - Upload `laravel/*` to `/domains/your-domain.com/laravel/`

4. **Configure `.env` file on server**

5. **Set permissions** (via File Manager or FTP)
   - `storage/` → 775
   - `bootstrap/cache/` → 775

## 📋 Essential Checklist

- [ ] PHP version matches Laravel requirements
- [ ] Database created in Hostinger panel
- [ ] `.env` file configured with production settings
- [ ] `APP_KEY` generated
- [ ] Storage permissions set (775)
- [ ] Migrations run
- [ ] Application tested

## 🔧 Important Commands

### After Each Update

```bash
cd /domains/your-domain.com/laravel

# Pull latest changes
git pull origin main

# Install dependencies
composer install --no-dev --optimize-autoloader

# Run migrations
php artisan migrate --force

# Optimize application
php artisan optimize
```

### Clear All Caches

```bash
php artisan cache:clear
php artisan config:clear
php artisan route:clear
php artisan view:clear
```

### Optimize for Production

```bash
php artisan config:cache
php artisan route:cache
php artisan view:cache
php artisan optimize
```

## 📁 Directory Structure

```
domains/your-domain.com/
├── public_html/              ← Web accessible (public/ folder contents)
│   ├── index.php
│   ├── .htaccess
│   └── [assets: css, js, images]
└── laravel/                  ← Laravel app (protected)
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

## ⚙️ Critical .env Settings

```env
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:your-generated-key
APP_URL=https://your-domain.com

DB_CONNECTION=mysql
DB_HOST=localhost
DB_DATABASE=u123456789_dbname
DB_USERNAME=u123456789_user
DB_PASSWORD=your_password

CACHE_DRIVER=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
```

## 🔐 Security Tips

1. **Never** set `APP_DEBUG=true` in production
2. **Always** use HTTPS (free SSL with Hostinger)
3. **Ensure** `.env` is in `/laravel/` (not public_html)
4. **Set** proper storage permissions (775, not 777 if possible)
5. **Keep** Laravel and dependencies updated

## 🐛 Troubleshooting

### 500 Internal Server Error
- Check storage permissions: `chmod -R 775 storage bootstrap/cache`
- Verify `.env` file exists and is valid
- Check error logs in Hostinger panel
- Ensure PHP version is compatible

### Database Connection Error
- Verify database credentials in `.env`
- Ensure database exists in Hostinger panel
- Use `localhost` as DB_HOST
- Check username format: `u123456789_username`

### 404 Not Found
- Check `.htaccess` file in public_html
- Ensure mod_rewrite is enabled
- Verify `index.php` path to Laravel

### Routes Not Working
- Clear route cache: `php artisan route:clear`
- Re-cache routes: `php artisan route:cache`
- Check `.htaccess` configuration

### View Errors
- Clear view cache: `php artisan view:clear`
- Check storage permissions
- Verify `resources/views/` directory exists

## 📞 Support Resources

- **Hostinger Support**: 24/7 Live Chat
- **Laravel Docs**: https://laravel.com/docs
- **Hostinger Tutorials**: https://www.hostinger.com/tutorials/
- **This Guide**: See `LARAVEL_DEPLOYMENT_GUIDE.md` for detailed instructions

## 🔄 Regular Maintenance

### Weekly
- Check error logs
- Monitor disk space
- Review security updates

### After Each Update
- Clear caches
- Test all features
- Check error logs
- Monitor performance

### Monthly
- Update Laravel dependencies: `composer update`
- Review and rotate logs
- Check SSL certificate validity
- Database optimization

## 🎯 Performance Optimization

```bash
# Run optimization script
bash optimize.sh

# Or manually:
php artisan optimize
php artisan config:cache
php artisan route:cache
php artisan view:cache
composer dump-autoload --optimize
```

## 📦 Files Included in This Package

- `LARAVEL_DEPLOYMENT_GUIDE.md` - Complete deployment guide
- `deploy.sh` - Automated deployment script (Git/SSH)
- `deploy-ftp.sh` - FTP deployment preparation script
- `optimize.sh` - Performance optimization script
- `.htaccess` - Apache configuration for public_html
- `.env.hostinger.example` - Example environment configuration
- `index.php.hostinger` - Modified entry point for shared hosting
- `QUICK_START.md` - This file

## 💡 Pro Tips

1. **Backup First**: Always backup before deploying updates
2. **Test Locally**: Match your local environment to production
3. **Use Git Tags**: Tag releases for easy rollbacks
4. **Monitor Logs**: Regularly check `storage/logs/laravel.log`
5. **Optimize Images**: Compress images before uploading
6. **Use CDN**: Consider Cloudflare for static assets
7. **Schedule Tasks**: Use Hostinger cron jobs for `artisan schedule:run`

## 🔗 Useful Links

- Make scripts executable: `chmod +x *.sh`
- Generate APP_KEY: `php artisan key:generate --show`
- Database migrations: `php artisan migrate --force`
- Create admin user: `php artisan tinker` → `User::create([...])`

---

**Need help?** Check `LARAVEL_DEPLOYMENT_GUIDE.md` for detailed instructions.

**Ready to deploy?** Run `bash deploy-ftp.sh` or `bash deploy.sh` to get started!

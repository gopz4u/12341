# Laravel Deployment Kit for Hostinger Shared Hosting

A comprehensive toolkit for deploying and updating Laravel applications on Hostinger's shared hosting environment.

## 📦 What's Included

This deployment kit provides everything you need to successfully deploy your Laravel application to Hostinger:

### Documentation
- **`QUICK_START.md`** - Quick reference guide for fast deployment
- **`LARAVEL_DEPLOYMENT_GUIDE.md`** - Complete, detailed deployment guide
- **`DEPLOYMENT_INSTRUCTIONS.txt`** - Step-by-step FTP deployment instructions (auto-generated)

### Deployment Scripts
- **`deploy.sh`** - Automated deployment script for Git/SSH method
- **`deploy-ftp.sh`** - FTP deployment package preparation script
- **`optimize.sh`** - Production optimization script

### Configuration Files
- **`.htaccess`** - Apache configuration for public_html directory
- **`.env.hostinger.example`** - Example environment configuration for Hostinger
- **`index.php.hostinger`** - Modified entry point for shared hosting structure

## 🚀 Quick Start

### Method 1: Git/SSH Deployment (Recommended)

If your Hostinger plan includes SSH access:

```bash
# 1. SSH into your server
ssh username@your-domain.com -p 65002

# 2. Navigate to your web directory
cd domains/your-domain.com

# 3. Clone your Laravel repository
git clone https://github.com/your-username/your-repo.git laravel

# 4. Copy the deployment script to your server
# (Upload deploy.sh via FTP or create it on server)

# 5. Run deployment
cd laravel
bash deploy.sh
```

### Method 2: FTP Deployment

If you only have FTP access:

```bash
# 1. Prepare deployment package locally
bash deploy-ftp.sh

# 2. This creates a deployment folder with:
#    - public_html/ folder (contains public assets)
#    - laravel/ folder (contains Laravel application)
#    - DEPLOYMENT_INSTRUCTIONS.txt

# 3. Upload via FTP:
#    - public_html/* → /domains/your-domain.com/public_html/
#    - laravel/* → /domains/your-domain.com/laravel/

# 4. Configure .env file on server with your credentials

# 5. Set permissions via Hostinger File Manager:
#    - storage/ → 775
#    - bootstrap/cache/ → 775
```

## 📋 Prerequisites

### On Your Hostinger Account
- Active shared hosting plan
- PHP version compatible with your Laravel version (7.4+ for Laravel 8/9, 8.0+ for Laravel 10)
- MySQL database created
- SSH access enabled (optional but recommended)
- SSL certificate installed (free with Hostinger)

### On Your Local Machine
- Git installed
- Composer installed
- Your Laravel project in a Git repository
- FTP client (if using FTP method)

## 🔧 Initial Setup on Hostinger

### 1. Create Database

1. Log into Hostinger control panel
2. Go to **Databases → MySQL Databases**
3. Click **Create Database**
4. Note your credentials:
   - Database name: `u123456789_dbname`
   - Username: `u123456789_user`
   - Password: `your_password`
   - Host: `localhost`

### 2. Enable SSH (if available)

1. Go to **Advanced → SSH Access**
2. Enable SSH access
3. Note the SSH port (usually 65002)
4. Note your SSH credentials

### 3. Configure PHP Version

1. Go to **Advanced → PHP Configuration**
2. Select PHP version (8.0+ recommended for Laravel 10)
3. Adjust PHP settings if needed:
   - `memory_limit`: 256M
   - `max_execution_time`: 300
   - `upload_max_filesize`: 128M

## 📁 Directory Structure

Your files should be organized like this on Hostinger:

```
/domains/
└── your-domain.com/
    ├── public_html/                    ← Web root (publicly accessible)
    │   ├── index.php                   ← Entry point (modified)
    │   ├── .htaccess                   ← Rewrite rules
    │   ├── favicon.ico
    │   ├── robots.txt
    │   ├── css/                        ← From Laravel public/css
    │   ├── js/                         ← From Laravel public/js
    │   └── images/                     ← From Laravel public/images
    │
    └── laravel/                        ← Laravel app (not web accessible)
        ├── app/
        ├── bootstrap/
        │   └── cache/                  ← Must be writable (775)
        ├── config/
        ├── database/
        ├── resources/
        ├── routes/
        ├── storage/                    ← Must be writable (775)
        │   ├── app/
        │   ├── framework/
        │   └── logs/
        ├── vendor/
        ├── .env                        ← Environment config
        ├── artisan
        └── composer.json
```

## ⚙️ Configuration

### Update index.php

The `index.php` in your `public_html` must point to your Laravel installation:

```php
// Load Laravel
require __DIR__.'/../laravel/vendor/autoload.php';
$app = require_once __DIR__.'/../laravel/bootstrap/app.php';
```

Use the provided `index.php.hostinger` file as a template.

### Configure .env

Copy `.env.hostinger.example` to `.env` and update:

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
```

Generate APP_KEY:
```bash
php artisan key:generate --show
```

## 🔄 Updating Your Application

### With SSH Access

```bash
# SSH into server
ssh username@your-domain.com -p 65002

# Navigate to your Laravel directory
cd domains/your-domain.com/laravel

# Run deployment script
bash deploy.sh
```

The script will:
- Enable maintenance mode
- Pull latest changes from Git
- Install/update dependencies
- Run migrations
- Clear and rebuild caches
- Optimize for production
- Disable maintenance mode

### Without SSH (Manual Update)

1. Run `deploy-ftp.sh` locally to prepare files
2. Backup current files on server
3. Upload updated files via FTP
4. If you have SSH access to run artisan commands:
   ```bash
   php artisan migrate --force
   php artisan optimize
   ```

## 🎯 Optimization

Run the optimization script after deployment:

```bash
bash optimize.sh
```

This will:
- Clear all caches
- Create optimized caches for config, routes, and views
- Optimize composer autoloader
- Set proper permissions
- Verify environment settings

## 🔐 Security Best Practices

1. **Environment**
   - Set `APP_ENV=production`
   - Set `APP_DEBUG=false`
   - Use strong `APP_KEY`

2. **File Permissions**
   - Laravel application: 755
   - Storage directories: 775
   - Never use 777 in production

3. **Database**
   - Use strong passwords
   - Don't use root user
   - Regular backups

4. **HTTPS**
   - Always use SSL (free with Hostinger)
   - Redirect HTTP to HTTPS in `.htaccess`

5. **Files**
   - Keep `.env` outside public_html
   - Don't commit `.env` to Git
   - Add `.gitignore` for sensitive files

## 🐛 Troubleshooting

### Common Issues

| Issue | Solution |
|-------|----------|
| 500 Internal Server Error | Check storage permissions (775), verify .env file |
| Database connection error | Verify credentials in .env, use localhost as host |
| Routes not working | Check .htaccess, clear route cache |
| View not found | Clear view cache, check file names (case-sensitive) |
| Composer dependencies | Run locally and upload vendor/ folder |
| Public assets not loading | Check paths in index.php, verify .htaccess |

### View Logs

```bash
# Application logs
tail -f storage/logs/laravel.log

# PHP error logs (via Hostinger panel)
# Tools → Error Logs
```

### Clear Everything

```bash
php artisan cache:clear
php artisan config:clear  
php artisan route:clear
php artisan view:clear
composer dump-autoload
```

## 📊 Performance Tips

1. **Enable OPcache** - PHP acceleration (usually enabled by default)
2. **Use CDN** - For static assets (Cloudflare free plan works great)
3. **Optimize Images** - Compress before uploading
4. **Database Indexing** - Index frequently queried columns
5. **Caching** - Use config/route/view caching in production
6. **Queue Jobs** - Use database queue for background tasks
7. **Lazy Loading** - Optimize Eloquent queries

## 🔄 Regular Maintenance

### After Each Update
- [ ] Pull latest code
- [ ] Run migrations
- [ ] Clear caches
- [ ] Test functionality
- [ ] Check error logs

### Weekly
- [ ] Review error logs
- [ ] Check disk space usage
- [ ] Monitor performance
- [ ] Security updates

### Monthly
- [ ] Update Laravel dependencies
- [ ] Optimize database
- [ ] Review and rotate logs
- [ ] Full backup

## 📚 Additional Resources

### Documentation
- [Laravel Deployment Docs](https://laravel.com/docs/deployment)
- [Hostinger Tutorials](https://www.hostinger.com/tutorials/)
- [Laravel Best Practices](https://github.com/alexeymezenin/laravel-best-practices)

### Hostinger Resources
- [SSH Access Guide](https://www.hostinger.com/tutorials/how-to-use-ssh)
- [PHP Version Management](https://www.hostinger.com/tutorials/how-to-change-php-version)
- [Database Management](https://www.hostinger.com/tutorials/mysql)

### Tools
- [Laravel Debugbar](https://github.com/barryvdh/laravel-debugbar) - Development only
- [Laravel Telescope](https://laravel.com/docs/telescope) - Debugging tool
- [Deployer](https://deployer.org/) - Advanced deployment tool

## 🤝 Support

### Hostinger Support
- 24/7 Live Chat in control panel
- Email support tickets
- Knowledge base: https://support.hostinger.com

### Laravel Community
- [Laravel Forums](https://laracasts.com/discuss)
- [Laravel Discord](https://discord.gg/laravel)
- [Stack Overflow](https://stackoverflow.com/questions/tagged/laravel)

## 📝 Checklist

Use this checklist for your first deployment:

- [ ] Database created in Hostinger
- [ ] SSH access enabled (if available)
- [ ] PHP version configured (8.0+ for Laravel 10)
- [ ] SSL certificate installed
- [ ] Laravel repository prepared
- [ ] `.env.hostinger.example` reviewed
- [ ] Deployment method chosen (Git/SSH or FTP)
- [ ] Files uploaded to correct directories
- [ ] `index.php` modified to point to Laravel
- [ ] `.htaccess` uploaded to public_html
- [ ] `.env` configured with production settings
- [ ] `APP_KEY` generated
- [ ] Storage permissions set (775)
- [ ] Database migrations run
- [ ] Caches optimized
- [ ] Application tested
- [ ] Error logs checked
- [ ] HTTPS working
- [ ] All routes accessible

## 🎉 Success!

If everything is working:
- Your Laravel app should be accessible at https://your-domain.com
- All routes should work correctly
- Static assets (CSS/JS/images) should load
- Database connections should work
- No errors in logs

## 📞 Getting Help

1. Check `LARAVEL_DEPLOYMENT_GUIDE.md` for detailed instructions
2. Review `QUICK_START.md` for common tasks
3. Check Hostinger error logs
4. Contact Hostinger support for hosting issues
5. Post in Laravel community for Laravel-specific questions

---

**Version**: 1.0.0  
**Last Updated**: December 2025  
**Compatible With**: Laravel 8, 9, 10, 11  
**Tested On**: Hostinger Shared Hosting

**Made with ❤️ for Laravel developers**

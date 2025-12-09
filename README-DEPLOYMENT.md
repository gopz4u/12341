# Quick Start: Deploying Laravel to Hostinger

## For First-Time Deployment

1. **Run the deployment script:**
   ```bash
   chmod +x deploy-hostinger.sh
   ./deploy-hostinger.sh
   ```

2. **Upload files to Hostinger:**
   - Upload all files (except `public_html` folder) to the parent directory of `public_html`
   - Upload contents of `public_html` folder to your `public_html` directory

3. **Configure environment:**
   - Create/update `.env` file on the server with your database credentials
   - Set `APP_ENV=production` and `APP_DEBUG=false`

4. **Set permissions:**
   ```bash
   chmod -R 755 storage
   chmod -R 755 bootstrap/cache
   ```

5. **Run migrations (if SSH available):**
   ```bash
   php artisan migrate --force
   ```

## For Updating Existing Installation

1. **Run the update script:**
   ```bash
   chmod +x update-live.sh
   ./update-live.sh
   ```

2. **Upload changed files to Hostinger**

3. **On the server (if SSH available):**
   ```bash
   composer install --no-dev --optimize-autoloader
   php artisan migrate --force  # if needed
   php artisan optimize
   ```

## File Structure on Hostinger

```
/domains/yourdomain.com/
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

/domains/yourdomain.com/public_html/
├── .htaccess
├── index.php
└── assets/ (CSS, JS, images)
```

## Important Notes

- Always backup before updating
- Test in staging first if possible
- Keep `.env` file secure and never commit it
- Use `APP_DEBUG=false` in production
- Clear caches after deployment

## Need Help?

See `DEPLOYMENT_GUIDE.md` for detailed instructions.

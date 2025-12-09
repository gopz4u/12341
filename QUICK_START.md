# Quick Start: Deploy Laravel to Hostinger

## Fastest Deployment Path

### 1. Configure Deployment Script

Edit `deploy-hostinger.sh` and update these lines:
```bash
REMOTE_HOST="your-domain.com"
REMOTE_USER="your-username"
REMOTE_PATH="/domains/your-domain.com/public_html"
```

### 2. Set Up SSH Access

```bash
# Generate SSH key (if you don't have one)
ssh-keygen -t rsa -b 4096

# Copy key to server
ssh-copy-id your-username@your-domain.com

# Test connection
ssh your-username@your-domain.com
```

### 3. Prepare Your Laravel Project

```bash
# Install dependencies
composer install --no-dev --optimize-autoloader

# Build assets (if using npm)
npm install && npm run build

# Generate application key (if not set)
php artisan key:generate
```

### 4. Deploy

```bash
# Run deployment script
./deploy-hostinger.sh
```

### 5. Configure Server

SSH into your server and run:

```bash
cd /domains/your-domain.com/public_html

# Create .env file (copy from .env.hostinger.example)
# Edit with your database credentials

# Set permissions
chmod -R 755 storage bootstrap/cache
chmod -R 775 storage/logs storage/framework

# Run migrations
php artisan migrate --force

# Cache for production
php artisan config:cache
php artisan route:cache
php artisan view:cache
```

## Alternative: Manual FTP Upload

1. **Prepare files locally:**
   - Remove `.git`, `node_modules`, `.env` folders
   - Build assets: `npm run build`

2. **Upload via FileZilla or Hostinger File Manager:**
   - Upload all files to `/public_html/`

3. **Configure via SSH:**
   ```bash
   cd /domains/your-domain.com/public_html
   # Follow steps from section 5 above
   ```

## Need Help?

- See `HOSTINGER_DEPLOYMENT_GUIDE.md` for detailed instructions
- See `DEPLOYMENT_CHECKLIST.md` for step-by-step checklist
- Check Laravel logs: `storage/logs/laravel.log`

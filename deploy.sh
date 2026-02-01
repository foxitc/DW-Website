#!/bin/bash
# DW Roofing - Deployment Script
# Run on VPS to deploy or update the application

set -e

APP_NAME="dw-roofing"
APP_DIR="/var/www/dw-roofing"
DOMAIN="d-w-roofing.co.uk"

echo "================================================"
echo "DW Roofing - Deployment Script"
echo "================================================"

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo "Please run as root (sudo ./deploy.sh)"
    exit 1
fi

# Create application directory
echo "[1/8] Setting up directories..."
mkdir -p "$APP_DIR"
cp -r . "$APP_DIR/"
chown -R www-data:www-data "$APP_DIR"

# Create Python virtual environment
echo "[2/8] Setting up Python environment..."
cd "$APP_DIR"
python3 -m venv venv
source venv/bin/activate
pip install --upgrade pip
pip install -r requirements.txt

# Set up environment file
echo "[3/8] Configuring environment..."
if [ ! -f "$APP_DIR/.env" ]; then
    cp "$APP_DIR/.env.example" "$APP_DIR/.env"
    echo "⚠️  Please edit $APP_DIR/.env with your SMTP credentials"
fi

# Install systemd service
echo "[4/8] Installing systemd service..."
cp "$APP_DIR/dw-roofing.service" /etc/systemd/system/
systemctl daemon-reload
systemctl enable dw-roofing
systemctl restart dw-roofing

# Set up Nginx
echo "[5/8] Configuring Nginx..."
cp "$APP_DIR/nginx.conf" /etc/nginx/sites-available/dw-roofing
ln -sf /etc/nginx/sites-available/dw-roofing /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx

# Set up SSL with Certbot (if not already done)
echo "[6/8] Checking SSL certificate..."
if [ ! -f "/etc/letsencrypt/live/$DOMAIN/fullchain.pem" ]; then
    echo "Obtaining SSL certificate..."
    certbot --nginx -d "$DOMAIN" -d "www.$DOMAIN" --non-interactive --agree-tos --email admin@fox-itc.co.uk
else
    echo "SSL certificate already exists"
fi

# Set up backup cron job
echo "[7/8] Setting up automated backups..."
chmod +x "$APP_DIR/backup.sh"
mkdir -p /var/backups/dw-roofing
(crontab -l 2>/dev/null | grep -v "dw-roofing/backup.sh"; echo "0 2 * * * $APP_DIR/backup.sh >> /var/log/dw-roofing-backup.log 2>&1") | crontab -

# Verify deployment
echo "[8/8] Verifying deployment..."
sleep 2
if systemctl is-active --quiet dw-roofing; then
    echo ""
    echo "================================================"
    echo "✅ Deployment successful!"
    echo "================================================"
    echo ""
    echo "Application: https://$DOMAIN"
    echo "Service:     systemctl status dw-roofing"
    echo "Logs:        journalctl -u dw-roofing -f"
    echo "Backups:     /var/backups/dw-roofing/"
    echo ""
    echo "⚠️  Don't forget to:"
    echo "   1. Edit /var/www/dw-roofing/.env with SMTP credentials"
    echo "   2. Set up GitHub repo: fox-itc/dw-roofing-website"
    echo ""
else
    echo "❌ Deployment failed - check logs with: journalctl -u dw-roofing"
    exit 1
fi

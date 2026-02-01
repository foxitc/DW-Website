# DW Roofing & Maintenance Website

Professional roofing services website for DW Roofing, serving the East Midlands region.

## Features

- **Responsive Design** - Works on desktop, tablet, and mobile
- **Contact Form** - Sends enquiries to info@d-w-roofing.co.uk
- **Click-to-Call** - Direct phone links throughout
- **SEO Optimised** - Meta tags, semantic HTML
- **Fast Loading** - Minimal dependencies, optimised assets

## Tech Stack

- **Backend**: Python Flask
- **Frontend**: HTML5, CSS3, Vanilla JavaScript
- **Icons**: Lucide Icons
- **Fonts**: Montserrat, Open Sans (Google Fonts)
- **Server**: Gunicorn + Nginx

## Local Development

```bash
# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install -r requirements.txt

# Copy environment file
cp .env.example .env
# Edit .env with your SMTP credentials

# Run development server
python app.py
```

Visit http://localhost:8095

## Deployment (VPS)

### Quick Deploy

```bash
# On VPS as root
git clone https://github.com/fox-itc/dw-roofing-website.git
cd dw-roofing-website
chmod +x deploy.sh
./deploy.sh
```

### Manual Setup

1. Copy files to `/var/www/dw-roofing/`
2. Create virtual environment and install requirements
3. Configure `.env` with SMTP credentials
4. Install systemd service
5. Configure Nginx
6. Set up SSL with Certbot

## Configuration

### Environment Variables (.env)

```
SMTP_SERVER=smtp.office365.com
SMTP_PORT=587
SMTP_USER=your-email@domain.com
SMTP_PASSWORD=your-app-password
```

### Ports

- Application: 8095 (internal)
- Nginx: 80/443 (external)

## File Structure

```
dw-roofing/
├── app.py              # Flask application
├── requirements.txt    # Python dependencies
├── .env.example        # Environment template
├── templates/
│   └── index.html      # Main page template
├── static/
│   ├── css/
│   │   └── style.css   # Stylesheet
│   ├── js/
│   │   └── main.js     # JavaScript
│   └── images/         # Local images (if any)
├── dw-roofing.service  # Systemd service file
├── nginx.conf          # Nginx configuration
├── backup.sh           # Backup script
└── deploy.sh           # Deployment script
```

## Maintenance

### Service Commands

```bash
# Check status
systemctl status dw-roofing

# Restart service
systemctl restart dw-roofing

# View logs
journalctl -u dw-roofing -f
```

### Backups

Automated daily backups run at 2am via cron.
Location: `/var/backups/dw-roofing/`

Manual backup:
```bash
/var/www/dw-roofing/backup.sh
```

## Contact

- **Phone**: 0115 779 2510
- **Email**: info@d-w-roofing.co.uk
- **Website**: https://d-w-roofing.co.uk

## License

© 2024 DW Roofing & Maintenance. All rights reserved.

---

Developed by [Fox ITC](https://fox-itc.co.uk)

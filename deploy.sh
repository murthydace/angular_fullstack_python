#!/bin/bash
# =============================================================================
# EC2 Deployment Script for Angular + FastAPI App
# Run this on your EC2 Ubuntu instance
# Usage: bash deploy.sh
# =============================================================================

set -e  # Exit on any error

EC2_IP="16.16.26.113"
APP_DIR="/var/www/sampleapp"
API_DIR="/var/www/sampleapp-api"

echo "======================================================"
echo " Deploying Angular + FastAPI App to EC2"
echo "======================================================"

# ── 1. Update system & install dependencies ───────────────────────────────────
echo ""
echo "[1/7] Installing system dependencies..."
sudo apt-get update -y
sudo apt-get install -y nginx python3 python3-pip python3-venv

# ── 2. Deploy FastAPI backend ─────────────────────────────────────────────────
echo ""
echo "[2/7] Setting up FastAPI backend..."
sudo mkdir -p $API_DIR
sudo chown ubuntu:ubuntu $API_DIR

# Copy backend files (run from your local machine via scp first, or paste manually)
# scp -i your-key.pem -r ./backend/* ubuntu@16.16.26.113:/var/www/sampleapp-api/

cd $API_DIR
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
deactivate

# ── 3. Install systemd service for FastAPI ────────────────────────────────────
echo ""
echo "[3/7] Installing FastAPI systemd service..."
# Update ExecStart to use venv python
sudo tee /etc/systemd/system/sampleapp.service > /dev/null <<EOF
[Unit]
Description=SampleApp FastAPI Backend
After=network.target

[Service]
User=ubuntu
WorkingDirectory=$API_DIR
ExecStart=$API_DIR/venv/bin/python -m uvicorn main:app --host 127.0.0.1 --port 8000 --workers 2
Restart=always
RestartSec=5
StandardOutput=journal
StandardError=journal
Environment=PYTHONUNBUFFERED=1

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable sampleapp
sudo systemctl restart sampleapp
echo "FastAPI service status:"
sudo systemctl status sampleapp --no-pager

# ── 4. Deploy Angular frontend ────────────────────────────────────────────────
echo ""
echo "[4/7] Deploying Angular frontend..."
sudo mkdir -p $APP_DIR
sudo chown ubuntu:ubuntu $APP_DIR

# Copy built files (run from your local machine via scp first)
# scp -i your-key.pem -r ./frontend/dist/frontend/browser/* ubuntu@16.16.26.113:/var/www/sampleapp/

echo "  → Place your built Angular files in $APP_DIR"

# ── 5. Configure Nginx ────────────────────────────────────────────────────────
echo ""
echo "[5/7] Configuring Nginx..."
sudo tee /etc/nginx/sites-available/sampleapp > /dev/null <<'NGINX'
server {
    listen 80;
    server_name 16.16.26.113;

    root /var/www/sampleapp;
    index index.html;

    location / {
        try_files $uri $uri/ /index.html;
    }

    location /api/ {
        proxy_pass         http://127.0.0.1:8000/;
        proxy_http_version 1.1;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
    }

    gzip on;
    gzip_types text/plain text/css application/json application/javascript;

    location ~* \.(js|css|ico|png|jpg|svg|woff2?)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
    }
}
NGINX

sudo ln -sf /etc/nginx/sites-available/sampleapp /etc/nginx/sites-enabled/sampleapp
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t
sudo systemctl restart nginx

echo ""
echo "[6/7] Checking services..."
echo "Nginx:   $(sudo systemctl is-active nginx)"
echo "FastAPI: $(sudo systemctl is-active sampleapp)"

echo ""
echo "======================================================"
echo " Deployment Complete!"
echo "======================================================"
echo " App URL:     http://$EC2_IP"
echo " API Docs:    http://$EC2_IP/api/docs"
echo " Health:      http://$EC2_IP/api/health"
echo "======================================================"

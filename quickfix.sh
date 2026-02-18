#!/bin/bash
# =============================================================================
# Quick Fix Script — Run this on your EC2 server via SSH
# Fixes: FastAPI not running + Nginx /api proxy
#
# SSH into EC2 first:
#   ssh -i "your-key.pem" ubuntu@16.16.26.113
#
# Then run:
#   bash quickfix.sh
# =============================================================================

set -e

API_DIR="/var/www/sampleapp-api"
FRONTEND_DIR="/var/www/sampleapp"

echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   EC2 Quick Fix: FastAPI + Nginx Setup       ║"
echo "╚══════════════════════════════════════════════╝"

# ── STEP 1: Check directories exist ──────────────────────────────────────────
echo ""
echo "[1/5] Checking directories..."
if [ ! -d "$API_DIR" ]; then
  echo "  ⚠ $API_DIR not found. Creating..."
  sudo mkdir -p $API_DIR
  sudo chown ubuntu:ubuntu $API_DIR
  echo "  → Upload your backend files first:"
  echo "    scp -i key.pem -r ./backend/* ubuntu@16.16.26.113:$API_DIR/"
  exit 1
fi

if [ ! -f "$API_DIR/main.py" ]; then
  echo "  ✗ main.py not found in $API_DIR"
  echo "  → Upload backend files: scp -i key.pem -r ./backend/* ubuntu@16.16.26.113:$API_DIR/"
  exit 1
fi
echo "  ✓ Backend files found"

# ── STEP 2: Setup Python venv & install deps ──────────────────────────────────
echo ""
echo "[2/5] Setting up Python virtual environment..."
cd $API_DIR

if [ ! -d "venv" ]; then
  python3 -m venv venv
  echo "  ✓ venv created"
fi

source venv/bin/activate
pip install --quiet -r requirements.txt
deactivate
echo "  ✓ Dependencies installed"

# ── STEP 3: Create & start systemd service ────────────────────────────────────
echo ""
echo "[3/5] Setting up FastAPI systemd service..."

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
sleep 2

if sudo systemctl is-active --quiet sampleapp; then
  echo "  ✓ FastAPI service is RUNNING"
else
  echo "  ✗ FastAPI service FAILED to start. Check logs:"
  sudo journalctl -u sampleapp -n 20 --no-pager
  exit 1
fi

# ── STEP 4: Verify FastAPI responds ───────────────────────────────────────────
echo ""
echo "[4/5] Verifying FastAPI health..."
sleep 1
HEALTH=$(curl -s http://127.0.0.1:8000/health || echo "FAILED")
if echo "$HEALTH" | grep -q "healthy"; then
  echo "  ✓ FastAPI health check: $HEALTH"
else
  echo "  ✗ FastAPI not responding: $HEALTH"
  sudo journalctl -u sampleapp -n 20 --no-pager
  exit 1
fi

# ── STEP 5: Configure Nginx ───────────────────────────────────────────────────
echo ""
echo "[5/5] Configuring Nginx..."

sudo tee /etc/nginx/sites-available/sampleapp > /dev/null <<'NGINX'
server {
    listen 80;
    server_name _;

    # Angular frontend
    root /var/www/sampleapp;
    index index.html;

    # Angular HTML5 routing
    location / {
        try_files $uri $uri/ /index.html;
    }

    # FastAPI proxy — /api/* → http://127.0.0.1:8000/*
    location /api/ {
        proxy_pass         http://127.0.0.1:8000/;
        proxy_http_version 1.1;
        proxy_set_header   Host              $host;
        proxy_set_header   X-Real-IP         $remote_addr;
        proxy_set_header   X-Forwarded-For   $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
        proxy_connect_timeout 10s;
    }

    # Cache static assets
    location ~* \.(js|css|ico|png|jpg|svg|woff2?)$ {
        expires 1y;
        add_header Cache-Control "public, immutable";
        try_files $uri =404;
    }

    # Gzip
    gzip on;
    gzip_vary on;
    gzip_types text/plain text/css application/json application/javascript text/xml;
}
NGINX

# Enable site, disable default
sudo ln -sf /etc/nginx/sites-available/sampleapp /etc/nginx/sites-enabled/sampleapp
sudo rm -f /etc/nginx/sites-enabled/default

# Test and reload Nginx
sudo nginx -t
sudo systemctl reload nginx
echo "  ✓ Nginx configured and reloaded"

# ── Final check ───────────────────────────────────────────────────────────────
echo ""
echo "╔══════════════════════════════════════════════╗"
echo "║   All Done! Verifying endpoints...           ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

API_VIA_NGINX=$(curl -s http://localhost/api/health || echo "FAILED")
echo "  /api/health via Nginx: $API_VIA_NGINX"
echo ""
echo "  Nginx:   $(sudo systemctl is-active nginx)"
echo "  FastAPI: $(sudo systemctl is-active sampleapp)"
echo ""
echo "  ✅ App:      http://16.16.26.113"
echo "  ✅ API Docs: http://16.16.26.113/api/docs"
echo "  ✅ Health:   http://16.16.26.113/api/health"

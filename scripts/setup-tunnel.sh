#!/bin/bash
set -euo pipefail

# Cloudflare Tunnel setup script
# Prerequisites: cloudflared installed, Cloudflare account with domain

echo "========================================="
echo "  Cloudflare Tunnel Setup"
echo "========================================="

# Check cloudflared
if ! command -v cloudflared &>/dev/null; then
  echo ""
  echo "[*] Installing cloudflared..."
  curl -L --output /tmp/cloudflared.deb \
    https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-amd64.deb
  sudo dpkg -i /tmp/cloudflared.deb
  rm /tmp/cloudflared.deb
  echo "  ✓ cloudflared installed"
fi

echo ""
echo "[1/3] Authenticate with Cloudflare..."
echo "  This will open a browser window."
echo "  Follow the instructions to authenticate."
cloudflared tunnel login

echo ""
echo "[2/3] Create tunnel..."
TUNNEL_NAME="portfolio-sre"
cloudflared tunnel create "$TUNNEL_NAME"

# Get tunnel ID
TUNNEL_ID=$(cloudflared tunnel list | grep "$TUNNEL_NAME" | awk '{print $1}')
echo "  ✓ Tunnel created: $TUNNEL_ID"

echo ""
echo "[3/3] Configure tunnel..."
cat > "$HOME/.cloudflared/config.yml" <<EOF
tunnel: $TUNNEL_ID
credentials-file: $HOME/.cloudflared/$TUNNEL_ID.json

ingress:
  - hostname: YOUR_DOMAIN.com
    service: https://localhost:443
    originRequest:
      noTLSVerify: false
  - hostname: "*.YOUR_DOMAIN.com"
    service: https://localhost:443
    originRequest:
      noTLSVerify: false
  - service: http_status:404
EOF

echo ""
echo "========================================="
echo "  Tunnel Configuration Complete!"
echo "========================================="
echo ""
echo "  Tunnel ID: $TUNNEL_ID"
echo "  Config:    ~/.cloudflared/config.yml"
echo ""
echo "  Next steps:"
echo "  1. Edit ~/.cloudflared/config.yml - replace YOUR_DOMAIN.com"
echo "  2. Route DNS: cloudflared tunnel route dns $TUNNEL_NAME YOUR_DOMAIN.com"
echo "  3. Run tunnel: cloudflared tunnel run $TUNNEL_NAME"
echo "  4. Or install as systemd service:"
echo "     sudo cloudflared service install"
echo ""
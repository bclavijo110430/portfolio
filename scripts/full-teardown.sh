#!/bin/bash
set -euo pipefail

# Full Teardown: Removes everything including backups
# Usage: ./scripts/full-teardown.sh

echo "========================================="
echo "  FULL TEARDOWN - Portfolio Infrastructure"
echo "========================================="
echo ""
echo "WARNING: This will destroy EVERYTHING including backups!"
echo "This action cannot be undone."
read -p "Type 'DELETE EVERYTHING' to confirm: " confirm

if [ "$confirm" != "DELETE EVERYTHING" ]; then
  echo "Aborted."
  exit 0
fi

echo ""
echo "[1/4] Running k3s uninstall..."
/usr/local/bin/k3s-uninstall.sh 2>/dev/null || true

echo ""
echo "[2/4] Cleaning up system files..."
rm -rf /var/lib/rancher/k3s
rm -rf /etc/rancher/k3s
rm -f /usr/local/bin/k3s

echo ""
echo "[3/4] Removing installed tools..."
rm -f /usr/local/bin/kubectl
rm -f /usr/local/bin/helm
rm -f /usr/local/bin/argocd
rm -rf "$HOME/.kube"
rm -rf "$HOME/.cloudflared"

echo ""
echo "[4/4] Removing project files..."
rm -rf /var/backups/portfolio

echo ""
echo "========================================="
echo "  Full Teardown Complete"
echo "========================================="
echo ""
echo "To reinstall from scratch:"
echo "  sudo ./scripts/bootstrap.sh"
echo "========================================="

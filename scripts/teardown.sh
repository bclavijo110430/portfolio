#!/bin/bash
set -euo pipefail

# Reset k3s and all infrastructure
# Usage: ./scripts/teardown.sh

echo "========================================="
echo "  Teardown Portfolio Infrastructure"
echo "========================================="
echo ""
echo "WARNING: This will destroy the entire k3s cluster!"
read -p "Are you sure? (yes/no): " confirm

if [ "$confirm" != "yes" ]; then
  echo "Aborted."
  exit 0
fi

echo ""
echo "[1/4] Uninstalling k3s..."
/usr/local/bin/k3s-uninstall.sh 2>/dev/null || true

echo ""
echo "[2/4] Cleaning up kubeconfig..."
rm -f "$HOME/.kube/config"

echo ""
echo "[3/4] Removing installed tools..."
sudo rm -f /usr/local/bin/kubectl
sudo rm -f /usr/local/bin/helm
sudo rm -f /usr/local/bin/argocd
sudo rm -f /usr/local/bin/k9s

echo ""
echo "[4/4] Removing cloudflared config..."
rm -rf "$HOME/.cloudflared"

echo ""
echo "========================================="
echo "  Teardown Complete"
echo "========================================="
echo ""
echo "  Run ./scripts/bootstrap.sh to reinstall."
echo ""
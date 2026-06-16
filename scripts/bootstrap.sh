#!/bin/bash
set -euo pipefail

# Bootstrap script for portfolio infrastructure
# Usage: ./scripts/bootstrap.sh

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

echo "========================================="
echo "  Portfolio SRE Infrastructure Bootstrap"
echo "========================================="

# Check prerequisites
echo ""
echo "[1/5] Checking prerequisites..."

check_cmd() {
  if ! command -v "$1" &>/dev/null; then
    echo "  ERROR: $1 is not installed. Please install it first."
    exit 1
  fi
  echo "  ✓ $1 found"
}

check_cmd ansible
check_cmd kubectl
check_cmd helm
check_cmd jq

# Check if running as root or with sudo
if [ "$EUID" -ne 0 ]; then
  echo ""
  echo "  This script needs sudo privileges for k3s installation."
  echo "  Please run: sudo ./scripts/bootstrap.sh"
  exit 1
fi

# Determine target user for kubeconfig
if [ -n "${SUDO_USER:-}" ]; then
  TARGET_USER="$SUDO_USER"
  TARGET_HOME=$(getent passwd "$SUDO_USER" | cut -d: -f6)
else
  TARGET_USER="root"
  TARGET_HOME="$HOME"
fi

# Run Ansible
echo ""
echo "[2/5] Running Ansible playbook..."
cd "$PROJECT_DIR/ansible"
ansible-playbook playbooks/site.yml

# Apply bootstrap k8s manifests
echo ""
echo "[3/5] Applying bootstrap k8s manifests..."
kubectl apply -f "$PROJECT_DIR/k8s/bootstrap/namespace.yaml"
kubectl apply -f "$PROJECT_DIR/k8s/bootstrap/cluster-issuer.yaml"

echo ""
echo "[4/5] Generating kubeconfig for user: $TARGET_USER..."
mkdir -p "$TARGET_HOME/.kube"
cp /etc/rancher/k3s/k3s.yaml "$TARGET_HOME/.kube/config"
chown "$(getent passwd "$TARGET_USER" | cut -d: -f3):$(getent passwd "$TARGET_USER" | cut -d: -f4)" "$TARGET_HOME/.kube/config"
chmod 600 "$TARGET_HOME/.kube/config"

# Fix server URL
sed -i 's/127.0.0.1/0.0.0.0/g' "$TARGET_HOME/.kube/config"

echo ""
echo "[5/5] Verifying cluster..."
kubectl get nodes -o wide
echo ""
kubectl get pods -A

echo ""
echo "========================================="
echo "  Bootstrap Complete!"
echo "========================================="
echo ""
echo "  Next steps:"
echo "  1. Update k8s/bootstrap/cluster-issuer.yaml with your email"
echo "  2. Update k8s/bootstrap/certificate.yaml with your domain"
echo "  3. Create cloudflare-api-token secret:"
echo "     kubectl create secret generic cloudflare-api-token \\"
echo "       -n cert-manager --from-literal=api-token=YOUR_TOKEN"
echo "  4. Setup Cloudflare Tunnel: ./scripts/setup-tunnel.sh"
echo ""
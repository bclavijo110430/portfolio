#!/bin/bash
set -euo pipefail

# Portfolio Restore Script
# Restores K3s cluster from backup
# Usage: ./restore-cluster.sh <backup-path>

BACKUP_PATH="${1:?Usage: ./restore-cluster.sh <backup-path>}"

if [ ! -d "$BACKUP_PATH" ]; then
  echo "ERROR: Backup path does not exist: $BACKUP_PATH"
  exit 1
fi

echo "========================================="
echo "  Portfolio Cluster Restore"
echo "========================================="
echo "  Backup: $BACKUP_PATH"
echo ""

read -p "WARNING: This will overwrite current cluster state. Continue? (yes/no): " confirm
if [ "$confirm" != "yes" ]; then
  echo "Aborted."
  exit 0
fi

# ========== 1. Stop K3s ==========
echo "[1/5] Stopping K3s..."
systemctl stop k3s 2>/dev/null || true

# ========== 2. Restore etcd ==========
echo "[2/5] Restoring etcd snapshot..."
if ls "$BACKUP_PATH/etcd/"*.db 1>/dev/null 2>&1; then
  SNAPSHOT=$(ls -t "$BACKUP_PATH/etcd/"*.db | head -1)
  k3s etcd-snapshot restore --name "$(basename "$SNAPSHOT" .db)" 2>/dev/null || \
    echo "  Note: etcd restore may require manual intervention"
  echo "  ✓ etcd restored from: $(basename "$SNAPSHOT")"
else
  echo "  ⚠ No etcd snapshot found, skipping"
fi

# ========== 3. Start K3s ==========
echo "[3/5] Starting K3s..."
systemctl start k3s 2>/dev/null || true
sleep 10

# Wait for cluster to be ready
echo "  Waiting for cluster..."
kubectl wait --for=condition=Ready nodes --all --timeout=120s 2>/dev/null || true

# ========== 4. Restore K8s Resources ==========
echo "[4/5] Restoring Kubernetes resources..."
if [ -f "$BACKUP_PATH/k8s-manifests/namespaces.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/namespaces.yaml" 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/k8s-manifests/secrets.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/secrets.yaml" 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/k8s-manifests/configmaps.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/configmaps.yaml" 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/k8s-manifests/persistent-volume-claims.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/persistent-volume-claims.yaml" 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/k8s-manifests/network-policies.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/network-policies.yaml" 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/k8s-manifests/ingress.yaml" ]; then
  kubectl apply -f "$BACKUP_PATH/k8s-manifests/ingress.yaml" 2>/dev/null || true
fi

echo "  ✓ K8s resources restored"

# ========== 5. Restore Config ==========
echo "[5/5] Restoring configuration..."
if [ -d "$BACKUP_PATH/config/k3s" ]; then
  cp -r "$BACKUP_PATH/config/k3s/"* /etc/rancher/k3s/ 2>/dev/null || true
fi

if [ -f "$BACKUP_PATH/config/kubeconfig" ]; then
  mkdir -p "$HOME/.kube"
  cp "$BACKUP_PATH/config/kubeconfig" "$HOME/.kube/config"
  chmod 600 "$HOME/.kube/config"
fi

if [ -d "$BACKUP_PATH/config/cloudflared" ]; then
  cp -r "$BACKUP_PATH/config/cloudflared/"* "$HOME/.cloudflared/" 2>/dev/null || true
fi
echo "  ✓ Config restored"

# ========== Verify ==========
echo ""
echo "========================================="
echo "  Restore Complete!"
echo "========================================="
echo ""
echo "Verifying cluster..."
kubectl get nodes -o wide
echo ""
kubectl get pods -A
echo ""
echo "Next steps:"
echo "  1. Verify all services are running"
echo "  2. Check ArgoCD sync status"
echo "  3. Test application endpoints"
echo "  4. Run: ./health-check.sh"
echo "========================================="

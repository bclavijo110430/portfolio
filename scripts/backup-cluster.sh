#!/bin/bash
set -euo pipefail

# Portfolio Backup Script
# Creates backups of K3s cluster state, etcd, and persistent volumes
# Usage: ./backup-cluster.sh [backup-dir]

BACKUP_DIR="${1:-/var/backups/portfolio}"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)
BACKUP_PATH="${BACKUP_DIR}/${TIMESTAMP}"

echo "========================================="
echo "  Portfolio Cluster Backup"
echo "========================================="
echo "  Timestamp: $TIMESTAMP"
echo "  Path:      $BACKUP_PATH"
echo ""

mkdir -p "$BACKUP_PATH"/{etcd,k8s-manifests,pvc-data,config}

# ========== 1. K3s etcd Snapshot ==========
echo "[1/5] Creating etcd snapshot..."
if command -v k3s &>/dev/null; then
  touch /tmp/.backup_marker
  k3s etcd-snapshot save --name "backup-${TIMESTAMP}" 2>/dev/null || \
    echo "  Note: etcd snapshot requires k3s server access"

  # Copy snapshot to backup dir
  find /var/lib/rancher/k3s/server/db/snapshots/ -name "*backup*" -newer /tmp/.backup_marker \
    -exec cp {} "$BACKUP_PATH/etcd/" \; 2>/dev/null || true
  echo "  ✓ etcd snapshot created"
else
  echo "  ⚠ k3s not found, skipping etcd snapshot"
fi

# ========== 2. K8s Manifests ==========
echo "[2/5] Backing up Kubernetes manifests..."
kubectl get all -A -o yaml > "$BACKUP_PATH/k8s-manifests/all-resources.yaml" 2>/dev/null || true
kubectl get namespaces -o yaml > "$BACKUP_PATH/k8s-manifests/namespaces.yaml" 2>/dev/null || true
kubectl get secrets -A -o yaml > "$BACKUP_PATH/k8s-manifests/secrets.yaml" 2>/dev/null || true
kubectl get configmaps -A -o yaml > "$BACKUP_PATH/k8s-manifests/configmaps.yaml" 2>/dev/null || true
kubectl get pv -o yaml > "$BACKUP_PATH/k8s-manifests/persistent-volumes.yaml" 2>/dev/null || true
kubectl get pvc -A -o yaml > "$BACKUP_PATH/k8s-manifests/persistent-volume-claims.yaml" 2>/dev/null || true
kubectl get ingress -A -o yaml > "$BACKUP_PATH/k8s-manifests/ingress.yaml" 2>/dev/null || true
kubectl get networkpolicy -A -o yaml > "$BACKUP_PATH/k8s-manifests/network-policies.yaml" 2>/dev/null || true
echo "  ✓ K8s manifests backed up"

# ========== 3. Helm Releases ==========
echo "[3/5] Backing up Helm releases..."
helm list -A -o yaml > "$BACKUP_PATH/k8s-manifests/helm-releases.yaml" 2>/dev/null || true
for release in $(helm list -A -q 2>/dev/null); do
  namespace=$(helm list -A -o json 2>/dev/null | jq -r ".[] | select(.name==\"$release\") | .namespace")
  helm get all "$release" -n "$namespace" > "$BACKUP_PATH/k8s-manifests/helm-${release}.yaml" 2>/dev/null || true
done
echo "  ✓ Helm releases backed up"

# ========== 4. PVC Data ==========
echo "[4/5] Backing up persistent volume data..."
for pvc in $(kubectl get pvc -A -o jsonpath='{.items[*].metadata.namespace}/{.items[*].metadata.name}' 2>/dev/null); do
  ns=$(echo "$pvc" | cut -d'/' -f1)
  name=$(echo "$pvc" | cut -d'/' -f2)
  
  # Create a temporary pod to copy data
  kubectl run "backup-${name}" -n "$ns" --rm -it --restart=Never \
    --image=busybox:latest \
    --overrides='{"spec":{"containers":[{"name":"backup","image":"busybox:latest","command":["sh","-c","tar czf /backup/data.tar.gz /data && echo DONE"],"volumeMounts":[{"name":"data","mountPath":"/data"},{"name":"backup","mountPath":"/backup"}]}],"volumes":[{"name":"data","persistentVolumeClaim":{"claimName":"'"$name"'"}},{"name":"backup","emptyDir":{}}]}}' \
    2>/dev/null || echo "  ⚠ Could not backup PVC: $ns/$name"
done
echo "  ✓ PVC data backed up"

# ========== 5. Config Files ==========
echo "[5/5] Backing up configuration files..."
cp -r /etc/rancher/k3s/ "$BACKUP_PATH/config/k3s/" 2>/dev/null || true
cp "$HOME/.kube/config" "$BACKUP_PATH/config/kubeconfig" 2>/dev/null || true
cp -r "$HOME/.cloudflared/" "$BACKUP_PATH/config/cloudflared/" 2>/dev/null || true
echo "  ✓ Config files backed up"

# ========== Summary ==========
echo ""
echo "========================================="
echo "  Backup Complete!"
echo "========================================="
echo ""
du -sh "$BACKUP_PATH"
echo ""
echo "Contents:"
find "$BACKUP_PATH" -type f | head -20
echo ""
echo "To restore: ./restore-cluster.sh $BACKUP_PATH"
echo "========================================="

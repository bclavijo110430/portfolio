#!/bin/bash
set -euo pipefail

# Chaos Test: Network Partition (simulates split-brain)
# Blocks all ingress/egress traffic to a pod using NetworkPolicy
# Usage: ./chaos-network-partition.sh [namespace] [app-label] [duration-seconds]

NAMESPACE="${1:-portfolio}"
APP="${2:-frontend}"
DURATION="${3:-30}"
POLICY_NAME="chaos-partition-${APP}"

echo "========================================="
echo "  Chaos Test: Network Partition"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  App:       $APP"
echo "  Duration:  ${DURATION}s"
echo ""

POD=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o jsonpath='{.items[0].metadata.name}')
echo "[1/3] Target pod: $POD"

# Create a NetworkPolicy that blocks all traffic to the app
echo "[2/3] Creating blocking NetworkPolicy..."
cat <<EOF | kubectl apply -f -
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: ${POLICY_NAME}
  namespace: ${NAMESPACE}
spec:
  podSelector:
    matchLabels:
      app.kubernetes.io/name: ${APP}
  policyTypes:
    - Ingress
    - Egress
EOF

echo "[3/3] Network partition active for ${DURATION}s"
echo "  - Ingress: BLOCKED"
echo "  - Egress: BLOCKED"
echo ""
echo "Monitor:"
echo "  - Does the pod get marked as unhealthy?"
echo "  - Does the readiness probe fail?"
echo "  - Does traffic shift to healthy pods?"

REMAINING=$DURATION
while [ $REMAINING -gt 0 ]; do
  printf "\r  Time remaining: %02d:%02d" $((REMAINING/60)) $((REMAINING%60))
  sleep 1
  REMAINING=$((REMAINING-1))
done
echo ""

# Remove the blocking policy
echo ""
echo "Removing blocking NetworkPolicy..."
kubectl delete networkpolicy "$POLICY_NAME" -n "$NAMESPACE" --ignore-not-found=true

echo ""
echo "========================================="
echo "  Network partition removed"
echo "  Check if pod recovered and re-registered"
echo "========================================="

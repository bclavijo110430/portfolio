#!/bin/bash
set -euo pipefail

# Chaos Test: Network Latency Injection
# Adds 500ms latency to a pod's egress traffic
# Usage: ./chaos-network-latency.sh [namespace] [app-label] [latency-ms]

NAMESPACE="${1:-portfolio}"
APP="${2:-chatbot}"
LATENCY="${3:-500}"
DURATION="${4:-60}"

echo "========================================="
echo "  Chaos Test: Network Latency"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  App:       $APP"
echo "  Latency:   ${LATENCY}ms"
echo "  Duration:  ${DURATION}s"
echo ""

POD=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o jsonpath='{.items[0].metadata.name}')
echo "[1/4] Target pod: $POD"

# Apply latency using tc via debug container (pods usually don't have tc)
echo "[2/4] Injecting ${LATENCY}ms latency..."
if kubectl debug -n "$NAMESPACE" "$POD" --target="$APP" -it --rm -- \
  sh -c "tc qdisc add dev eth0 root netem delay ${LATENCY}ms 2>/dev/null || \
         tc qdisc change dev eth0 root netem delay ${LATENCY}ms"; then
  echo "  ✓ Latency injected"
else
  echo "  ⚠ Could not inject latency. This pod may not support tc."
  exit 1
fi

echo "[3/4] Latency active for ${DURATION}s..."
echo "  Monitor the application during this period."

REMAINING=$DURATION
while [ $REMAINING -gt 0 ]; do
  printf "\r  Time remaining: %02d:%02d" $((REMAINING/60)) $((REMAINING%60))
  sleep 1
  REMAINING=$((REMAINING-1))
done
echo ""

# Remove latency
echo "[4/4] Removing latency injection..."
kubectl debug -n "$NAMESPACE" "$POD" --target="$APP" -it --rm -- \
  sh -c "tc qdisc del dev eth0 root 2>/dev/null" || true

echo ""
echo "========================================="
echo "  Latency injection removed"
echo "  Check application logs for errors"
echo "========================================="

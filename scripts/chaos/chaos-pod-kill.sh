#!/bin/bash
set -euo pipefail

# Chaos Test: Pod Kill
# Validates self-healing: pods should restart automatically
# Usage: ./chaos-pod-kill.sh [namespace] [app-label]

NAMESPACE="${1:-portfolio}"
APP="${2:-frontend}"
TEST_ID=$(date +%s)

echo "========================================="
echo "  Chaos Test: Pod Kill"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  App:       $APP"
echo "  Test ID:   $TEST_ID"
echo ""

# Record initial pod count
INITIAL_PODS=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" --no-headers | wc -l)
echo "[1/5] Initial pod count: $INITIAL_PODS"

# Record initial restart counts
echo "[2/5] Recording initial state..."
kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o json | \
  jq -r '.items[] | "\(.metadata.name): \(.status.containerStatuses[0].restartCount // 0) restarts"'

# Kill a random pod
TARGET_POD=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o jsonpath='{.items[0].metadata.name}')
echo "[3/5] Killing pod: $TARGET_POD"
kubectl delete pod "$TARGET_POD" -n "$NAMESPACE" --grace-period=0 --force

# Wait for recovery
echo "[4/5] Waiting for pod recovery..."
kubectl rollout status deployment/"$APP" -n "$NAMESPACE" --timeout=120s

# Verify
echo "[5/5] Verifying recovery..."
RECOVERED_PODS=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" --no-headers | wc -l)
echo ""
echo "Results:"
echo "  Initial pods:  $INITIAL_PODS"
echo "  Recovered pods: $RECOVERED_PODS"

if [ "$RECOVERED_PODS" -eq "$INITIAL_PODS" ]; then
  echo "  Status: PASS - Self-healing confirmed"
else
  echo "  Status: FAIL - Pod count mismatch"
  exit 1
fi

# Show restart counts
echo ""
echo "Post-test restart counts:"
kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o json | \
  jq -r '.items[] | "\(.metadata.name): \(.status.containerStatuses[0].restartCount // 0) restarts"'

echo ""
echo "========================================="
echo "  Test Complete"
echo "========================================="

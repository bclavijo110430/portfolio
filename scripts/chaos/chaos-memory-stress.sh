#!/bin/bash
set -euo pipefail

# Chaos Test: Pod Memory Pressure
# Tests OOMKill behavior and memory limits
# Usage: ./chaos-memory-stress.sh [namespace] [app-label] [duration-seconds]

NAMESPACE="${1:-portfolio}"
APP="${2:-chatbot}"
DURATION="${3:-60}"

echo "========================================="
echo "  Chaos Test: Memory Pressure"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  App:       $APP"
echo "  Duration:  ${DURATION}s"
echo ""

POD=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o jsonpath='{.items[0].metadata.name}')
echo "[1/3] Target pod: $POD"

# Get memory limit
MEM_LIMIT=$(kubectl get pod "$POD" -n "$NAMESPACE" -o jsonpath='{.spec.containers[0].resources.limits.memory}')
echo "  Memory limit: $MEM_LIMIT"

# Record initial state
echo "[2/3] Recording initial memory usage..."
kubectl top pod "$POD" -n "$NAMESPACE" 2>/dev/null || echo "  (metrics-server may not be available)"

# Apply memory stress
echo "[3/3] Applying memory pressure..."
kubectl debug -n "$NAMESPACE" "$POD" --target="$APP" -it --rm -- \
  sh -c "apt-get update -qq && apt-get install -y -qq stress-ng > /dev/null 2>&1 && \
         stress-ng --vm 1 --vm-bytes 80% --timeout ${DURATION}s --metrics-brief" &

STRESS_PID=$!

# Monitor
echo ""
echo "Monitoring memory during stress test..."
REMAINING=$DURATION
while [ $REMAINING -gt 0 ]; do
  MEM=$(kubectl top pod "$POD" -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $3}' || echo "N/A")
  printf "\r  Time: %02d:%02d | Memory: %s" $((REMAINING/60)) $((REMAINING%60)) "$MEM"
  sleep 5
  REMAINING=$((REMAINING-5))
done
echo ""

wait $STRESS_PID 2>/dev/null || true

# Check for OOMKill
echo ""
echo "Checking for OOMKill events..."
kubectl get events -n "$NAMESPACE" --field-selector involvedObject.name="$POD",reason=OOMKilling 2>/dev/null | tail -5

echo ""
echo "========================================="
echo "  Memory pressure test complete"
echo "  Check if pod was OOMKilled and restarted"
echo "  kubectl describe pod $POD -n $NAMESPACE"
echo "========================================="

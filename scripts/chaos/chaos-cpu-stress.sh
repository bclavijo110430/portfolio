#!/bin/bash
set -euo pipefail

# Chaos Test: CPU Stress
# Applies CPU pressure to test HPA scaling and resource limits
# Usage: ./chaos-cpu-stress.sh [namespace] [app-label] [cpu-cores] [duration-seconds]

NAMESPACE="${1:-portfolio}"
APP="${2:-chatbot}"
CPU_CORES="${3:-2}"
DURATION="${4:-60}"

echo "========================================="
echo "  Chaos Test: CPU Stress"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  App:       $APP"
echo "  CPU Cores: $CPU_CORES"
echo "  Duration:  ${DURATION}s"
echo ""

POD=$(kubectl get pods -n "$NAMESPACE" -l "app.kubernetes.io/name=$APP" -o jsonpath='{.items[0].metadata.name}')
echo "[1/3] Target pod: $POD"

# Record initial metrics
echo "[2/3] Recording initial CPU usage..."
kubectl top pod "$POD" -n "$NAMESPACE" 2>/dev/null || echo "  (metrics-server may not be available)"

# Apply CPU stress using a temporary container
echo "[3/3] Applying CPU stress (${CPU_CORES} cores for ${DURATION}s)..."
kubectl debug -n "$NAMESPACE" "$POD" --target="$APP" -it --rm -- \
  sh -c "apt-get update -qq && apt-get install -y -qq stress-ng > /dev/null 2>&1 && \
         stress-ng --cpu $CPU_CORES --timeout ${DURATION}s --metrics-brief" &

STRESS_PID=$!

# Monitor during stress
echo ""
echo "Monitoring during stress test..."
REMAINING=$DURATION
while [ $REMAINING -gt 0 ]; do
  CPU=$(kubectl top pod "$POD" -n "$NAMESPACE" --no-headers 2>/dev/null | awk '{print $2}' || echo "N/A")
  printf "\r  Time: %02d:%02d | CPU: %s" $((REMAINING/60)) $((REMAINING%60)) "$CPU"
  sleep 5
  REMAINING=$((REMAINING-5))
done
echo ""

wait $STRESS_PID 2>/dev/null || true

echo ""
echo "========================================="
echo "  CPU stress test complete"
echo "  Check HPA status:"
echo "  kubectl get hpa -n $NAMESPACE"
echo "========================================="

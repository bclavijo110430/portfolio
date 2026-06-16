#!/bin/bash
set -euo pipefail

# Chaos Runner: Executes all chaos tests in sequence
# Usage: ./chaos-runner.sh [namespace]

NAMESPACE="${1:-portfolio}"
RESULTS_FILE="/tmp/chaos-results-$(date +%s).md"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "========================================="
echo "  Chaos Test Runner"
echo "========================================="
echo "  Namespace: $NAMESPACE"
echo "  Results:   $RESULTS_FILE"
echo ""

cat > "$RESULTS_FILE" <<EOF
# Chaos Test Results

**Date:** $(date -u +"%Y-%m-%d %H:%M:%S UTC")
**Namespace:** $NAMESPACE
**Cluster:** $(kubectl config current-context)

## Test Results

| Test | Status | Duration | Notes |
|------|--------|----------|-------|
EOF

run_test() {
  local test_name="$1"
  local test_script="$2"
  shift 2
  local args=("$@")

  echo "Running: $test_name..."
  START=$(date +%s)

  if bash "$SCRIPT_DIR/$test_name.sh" "${args[@]}" 2>&1 | tee -a /tmp/chaos-output.txt; then
    STATUS="PASS"
  else
    STATUS="FAIL"
  fi

  END=$(date +%s)
  DURATION=$((END - START))

  echo "| $test_name | $STATUS | ${DURATION}s | |" >> "$RESULTS_FILE"
  echo "  → $STATUS (${DURATION}s)"
  rm -f /tmp/chaos-output.txt
}

# Pre-flight checks
echo "[Pre-flight] Checking cluster health..."
if ! kubectl cluster-info &>/dev/null; then
  echo "ERROR: Cannot reach Kubernetes API"
  exit 1
fi

kubectl get pods -n "$NAMESPACE" --no-headers | while read -r line; do
  echo "  $line"
done

echo ""
echo "========================================="
echo "  Starting Chaos Tests"
echo "========================================="

# Run tests
run_test "chaos-pod-kill" "chaos-pod-kill.sh" "$NAMESPACE" "frontend"
echo ""
run_test "chaos-network-latency" "chaos-network-latency.sh" "$NAMESPACE" "chatbot" "200" "30"
echo ""
run_test "chaos-cpu-stress" "chaos-cpu-stress.sh" "$NAMESPACE" "backend" "1" "30"
echo ""
run_test "chaos-memory-stress" "chaos-memory-stress.sh" "$NAMESPACE" "chatbot" "30"
echo ""
run_test "chaos-network-partition" "chaos-network-partition.sh" "$NAMESPACE" "frontend" "15"

# Summary
echo ""
echo "========================================="
echo "  Chaos Tests Complete"
echo "========================================="
echo ""
cat "$RESULTS_FILE"
echo ""
echo "Results saved to: $RESULTS_FILE"

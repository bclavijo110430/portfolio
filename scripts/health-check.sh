#!/bin/bash
set -euo pipefail

# Health check script for portfolio infrastructure
# Usage: ./scripts/health-check.sh

echo "========================================="
echo "  Portfolio Infrastructure Health Check"
echo "========================================="
echo ""

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

check_pass() { echo -e "  ${GREEN}✓${NC} $1"; }
check_fail() { echo -e "  ${RED}✗${NC} $1"; }
check_warn() { echo -e "  ${YELLOW}⚠${NC} $1"; }

# 1. Cluster status
echo "[Cluster Status]"
if kubectl cluster-info &>/dev/null; then
  check_pass "Kubernetes API is reachable"
else
  check_fail "Cannot reach Kubernetes API"
  exit 1
fi

# 2. Node status
echo ""
echo "[Node Status]"
NODE_STATUS=$(kubectl get nodes -o jsonpath='{.items[0].status.conditions[-1:].status}')
if [ "$NODE_STATUS" = "True" ]; then
  check_pass "Node is Ready"
else
  check_fail "Node is NOT Ready"
fi

# 3. Core pods
echo ""
echo "[Core System Pods]"
CORE_PODS=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | wc -l)
RUNNING_PODS=$(kubectl get pods -n kube-system --no-headers 2>/dev/null | grep -c "Running" || true)

if [ "$RUNNING_PODS" -eq "$CORE_PODS" ] && [ "$CORE_PODS" -gt 0 ]; then
  check_pass "All $CORE_PODS core pods are running"
else
  check_warn "$RUNNING_PODS/$CORE_PODS core pods are running"
fi

# 4. Ingress controller
echo ""
echo "[Ingress Controller]"
INGRESS_PODS=$(kubectl get pods -n ingress-nginx --no-headers 2>/dev/null | grep -c "Running" || true)
if [ "$INGRESS_PODS" -gt 0 ]; then
  check_pass "NGINX Ingress is running ($INGRESS_PODS pods)"
else
  check_warn "NGINX Ingress not found or not running"
fi

# 5. cert-manager
echo ""
echo "[cert-manager]"
CERT_PODS=$(kubectl get pods -n cert-manager --no-headers 2>/dev/null | grep -c "Running" || true)
if [ "$CERT_PODS" -gt 0 ]; then
  check_pass "cert-manager is running ($CERT_PODS pods)"
else
  check_warn "cert-manager not found or not running"
fi

# 6. ArgoCD
echo ""
echo "[ArgoCD]"
ARGOCD_PODS=$(kubectl get pods -n argocd --no-headers 2>/dev/null | grep -c "Running" || true)
if [ "$ARGOCD_PODS" -gt 0 ]; then
  check_pass "ArgoCD is running ($ARGOCD_PODS pods)"
else
  check_warn "ArgoCD not found or not running"
fi

# 7. Monitoring
echo ""
echo "[Monitoring Stack]"
MONITORING_PODS=$(kubectl get pods -n monitoring --no-headers 2>/dev/null | grep -c "Running" || true)
if [ "$MONITORING_PODS" -gt 0 ]; then
  check_pass "Monitoring stack is running ($MONITORING_PODS pods)"
else
  check_warn "Monitoring stack not found or not running"
fi

# 8. MetalLB
echo ""
echo "[MetalLB]"
METALLB_PODS=$(kubectl get pods -n metallb-system --no-headers 2>/dev/null | grep -c "Running" || true)
if [ "$METALLB_PODS" -gt 0 ]; then
  check_pass "MetalLB is running ($METALLB_PODS pods)"
else
  check_warn "MetalLB not found or not running"
fi

# 9. LoadBalancer services
echo ""
echo "[LoadBalancer Services]"
kubectl get svc -A --field-selector spec.type=LoadBalancer --no-headers 2>/dev/null | while read -r line; do
  SVC_NAME=$(echo "$line" | awk '{print $1"/"$2}')
  SVC_IP=$(echo "$line" | awk '{print $5}')
  if [ "$SVC_IP" != "<pending>" ] && [ -n "$SVC_IP" ]; then
    check_pass "$SVC_NAME → $SVC_IP"
  else
    check_warn "$SVC_NAME → pending"
  fi
done

# 10. Resource usage
echo ""
echo "[Resource Usage]"
kubectl top nodes 2>/dev/null || check_warn "metrics-server not available"

echo ""
echo "========================================="
echo "  Health Check Complete"
echo "========================================="
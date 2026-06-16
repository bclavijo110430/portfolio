# Runbook: High Latency

**Alert:** `HighLatencyP99` / `CriticalLatencyP99`
**Severity:** Warning / Critical
**Namespace:** portfolio

## Symptoms
- P99 latency > 1s (warning) or > 3s (critical)
- Slow page loads
- Timeouts on API calls

## Impact
- Poor user experience
- Potential timeout cascades
- SLA risk if sustained

## Diagnosis

### 1. Identify latency source
```bash
# Check per-service latency
curl -s 'http://prometheus:9090/api/v1/query?query=histogram_quantile(0.99,sum(rate(http_request_duration_seconds_bucket{namespace="portfolio"}[5m])) by (le,job))'
```

### 2. Check resource utilization
```bash
kubectl top pods -n portfolio
kubectl top nodes
```

### 3. Check for resource throttling
```bash
# CPU throttling
kubectl describe pod <pod-name> -n portfolio | grep -i "throttled"

# Memory pressure
kubectl describe pod <pod-name> -n portfolio | grep -i "memory"
```

### 4. Check for slow queries/operations
```bash
# Check Ollama response times
kubectl logs -l app.kubernetes.io/name=chatbot -n portfolio | grep -i "latency\|duration"

# Check backend response times
kubectl logs -l app.kubernetes.io/name=backend -n portfolio | grep -i "latency\|duration"
```

## Remediation

### If caused by resource exhaustion
```bash
# Increase resource limits
kubectl patch deployment <app> -n portfolio -p '{"spec":{"template":{"spec":{"containers":[{"name":"<app>","resources":{"limits":{"cpu":"1000m","memory":"1Gi"}}}]}}}}'

# Scale up
kubectl scale deployment/<app> --replicas=<N> -n portfolio
```

### If caused by Ollama model loading
```bash
# Check model status
kubectl exec -it deployment/chatbot -n portfolio -- curl http://ollama:11434/api/tags

# Pre-load model
kubectl exec -it deployment/chatbot -n portfolio -- curl -s http://ollama:11434/api/generate -d '{"model":"phi3:mini","prompt":"warm up","stream":false}'
```

### If caused by network issues
```bash
# Check Ingress controller
kubectl top pods -n ingress-nginx

# Check NetworkPolicies
kubectl get networkpolicy -n portfolio -o yaml
```

### If caused by disk I/O
```bash
# Check disk usage
kubectl exec -it <pod-name> -n portfolio -- df -h

# Check I/O wait
ssh <node-ip> "iostat -x 1 5"
```

## Escalation
- If P99 > 5s: Immediate investigation required
- If multiple services affected: Check infrastructure
- If persists > 10 minutes: Escalate to on-call

## Post-Incident
1. Document latency breakdown
2. Identify optimization opportunities
3. Review resource allocation
4. Consider adding caching or rate limiting
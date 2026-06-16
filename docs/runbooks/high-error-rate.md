# Runbook: High Error Rate

**Alert:** `HighErrorRate` / `CriticalErrorRate`
**Severity:** Warning / Critical
**Namespace:** portfolio

## Symptoms
- Error rate > 1% (warning) or > 5% (critical)
- Users experiencing 5xx errors
- API responses failing

## Impact
- Degraded user experience
- Error budget consumption
- Potential cascading failures

## Diagnosis

### 1. Identify affected service
```bash
# Check Prometheus metrics
curl -s 'http://prometheus:9090/api/v1/query?query=sum(rate(http_requests_total{status=~"5..",namespace="portfolio"}[5m])) by (job)'
```

### 2. Check application logs
```bash
# Frontend
kubectl logs -l app.kubernetes.io/name=frontend -n portfolio --tail=50

# Backend
kubectl logs -l app.kubernetes.io/name=backend -n portfolio --tail=50

# Chatbot
kubectl logs -l app.kubernetes.io/name=chatbot -n portfolio --tail=50
```

### 3. Check for recent deployments
```bash
kubectl rollout history deployment/<app> -n portfolio
```

### 4. Check downstream dependencies
```bash
# Check if Ollama is responding
kubectl exec -it deployment/chatbot -n portfolio -- curl -s http://ollama:11434/

# Check database connectivity
kubectl exec -it deployment/backend -n portfolio -- curl -s http://backend:8080/healthz
```

## Remediation

### If caused by recent deployment
```bash
# Rollback
kubectl rollout undo deployment/<app> -n portfolio

# Or rollback to specific revision
kubectl rollout undo deployment/<app> -n portfolio --to-revision=<N>
```

### If caused by resource exhaustion
```bash
# Scale up
kubectl scale deployment/<app> --replicas=<N> -n portfolio

# Check HPA
kubectl get hpa -n portfolio
```

### If caused by downstream dependency
```bash
# Restart dependent service
kubectl rollout restart deployment/ollama -n portfolio

# Check Ollama model status
kubectl exec -it deployment/chatbot -n portfolio -- curl http://ollama:11434/api/tags
```

### If caused by network issues
```bash
# Check NetworkPolicies
kubectl get networkpolicy -n portfolio

# Test connectivity
kubectl exec -it deployment/backend -n portfolio -- wget -qO- http://chatbot:8000/health
```

## Escalation
- If error rate > 10%: Immediate rollback required
- If multiple services affected: Check infrastructure
- If persists after rollback: Escalate to on-call

## Post-Incident
1. Create incident report
2. Update SLO dashboard
3. Review error budget impact
4. Add monitoring for root cause if not detected
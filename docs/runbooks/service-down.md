# Runbook: Service Down

**Alert:** `ServiceDown`
**Severity:** Critical
**Namespace:** portfolio

## Symptoms
- Prometheus alert firing: `up{namespace="portfolio"} == 0`
- Service unreachable via Ingress
- Users cannot access the application

## Impact
- Complete service outage for affected component
- Potential data loss for in-flight requests

## Diagnosis

### 1. Identify the affected service
```bash
kubectl get pods -n portfolio -o wide
kubectl get svc -n portfolio
```

### 2. Check pod status
```bash
kubectl describe pod <pod-name> -n portfolio
kubectl logs <pod-name> -n portfolio --tail=100
```

### 3. Check events
```bash
kubectl get events -n portfolio --sort-by='.lastTimestamp' | tail -20
```

### 4. Check resource usage
```bash
kubectl top pods -n portfolio
kubectl top nodes
```

## Remediation

### If pod is CrashLooping
```bash
# Check logs for errors
kubectl logs <pod-name> -n portfolio --previous

# Restart deployment
kubectl rollout restart deployment/<app> -n portfolio

# If persistent, check image
kubectl get deployment <app> -n portfolio -o yaml | grep image
```

### If pod is Pending
```bash
# Check resource constraints
kubectl describe pod <pod-name> -n portfolio | grep -A5 "Events"

# Check node resources
kubectl describe nodes | grep -A10 "Allocated resources"
```

### If node is NotReady
```bash
# Check node status
kubectl get nodes
kubectl describe node <node-name>

# Check system resources
ssh <node-ip> "top -bn1 | head -20"
ssh <node-ip> "df -h"
```

## Escalation
- If pod restarts > 5 times in 10 minutes: Check for OOMKill or application bugs
- If node NotReady > 5 minutes: Check physical infrastructure
- If service unreachable > 2 minutes: Check Ingress and NetworkPolicies

## Post-Incident
1. Create postmortem document
2. Update runbook if new failure mode discovered
3. Review SLO impact and error budget consumption
4. Implement automated remediation if applicable
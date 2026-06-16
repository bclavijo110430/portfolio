# Deployment Guide

Guía completa de despliegue del portafolio SRE.

## Prerrequisitos

### Hardware
- **CPU:** 4+ cores recomendados
- **RAM:** 16GB mínimo (8GB para k3s + apps, 8GB para Ollama)
- **Storage:** 50GB+ disponibles
- **Red:** Conexión a internet para pull de imágenes y Cloudflare Tunnel

### Software
- Ubuntu 22.04+ (o similar)
- `curl`, `git`, `ansible` instalados

### Dominio
- Dominio registrado con DNS en Cloudflare
- API token de Cloudflare con permisos: Zone.Zone, Zone.DNS

## Instalación Rápida

### 1. Clonar el repositorio
```bash
git clone https://github.com/YOUR_USER/portfolio.git
cd portfolio
```

### 2. Configurar variables
```bash
# Reemplazar placeholders en todo el proyecto
find . -type f -name "*.yaml" -o -name "*.yml" -o -name "*.json" | \
  xargs sed -i 's/YOUR_DOMAIN.com/tu-dominio.com/g'
find . -type f -name "*.yaml" -o -name "*.yml" | \
  xargs sed -i 's/YOUR_USER/tu-usuario/g'
```

### 3. Ejecutar bootstrap
```bash
sudo ./scripts/bootstrap.sh
```

Esto instalará:
- K3s (single-node cluster)
- MetalLB (LoadBalancer on-prem)
- NGINX Ingress Controller
- cert-manager (TLS automático)
- ArgoCD (GitOps)
- Prometheus + Grafana + Loki (Observabilidad)

### 4. Configurar Cloudflare Tunnel
```bash
./scripts/setup-tunnel.sh
```

### 5. Verificar
```bash
./scripts/health-check.sh
```

## Estructura de URLs

| Servicio | URL |
|----------|-----|
| Portafolio | `https://TU_DOMINIO.com` |
| API Backend | `https://api.TU_DOMINIO.com` |
| Chatbot | `https://chatbot.TU_DOMINIO.com` |
| ArgoCD | `https://argocd.TU_DOMINIO.com` |
| Grafana | `https://grafana.TU_DOMINIO.com` |
| Prometheus | `https://prometheus.TU_DOMINIO.com` |
| Status Page | `https://status.TU_DOMINIO.com` |

## ArgoCD Setup

### 1. Obtener contraseña inicial
```bash
kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath="{.data.password}" | base64 -d
```

### 2. Login
```bash
argocd login argocd.TU_DOMINIO.com
```

### 3. Aplicar proyecto y root app
```bash
kubectl apply -f k8s/infrastructure/argocd/project.yaml
kubectl apply -f k8s/infrastructure/argocd/root-app.yaml
```

### 4. Sync
```bash
argocd app sync portfolio-root
```

## Ollama Setup

### 1. Esperar a que Ollama esté listo
```bash
kubectl wait --for=condition=Ready pods -l app.kubernetes.io/name=ollama -n portfolio --timeout=300s
```

### 2. Descargar modelos
```bash
kubectl apply -f k8s/apps/chatbot/ollama-init-job.yaml
```

### 3. Verificar modelos
```bash
kubectl exec -it deployment/ollama -n portfolio -- ollama list
```

## Monitoreo

### Acceder a Grafana
```bash
# URL: https://grafana.TU_DOMINIO.com
# Usuario: admin
# Contraseña: portfolio-sre
```

### Dashboards disponibles
- **SRE Overview:** SLOs, uptime, latency, error rates
- **Applications:** Métricas por aplicación
- **Infrastructure:** CPU, memoria, disco, red

### Alertas
Las alertas se envían a Discord/Slack via webhook. Configurar en AlertManager.

## Backup

### Backup manual
```bash
sudo ./scripts/backup-cluster.sh
```

### Backup automático (cron)
```bash
# Agregar al crontab
0 2 * * * /path/to/portfolio/scripts/backup-cluster.sh /var/backups/portfolio
```

## Restore

```bash
sudo ./scripts/restore-cluster.sh /var/backups/portfolio/YYYYMMDD-HHMMSS
```

## Chaos Testing

### Ejecutar todos los tests
```bash
./scripts/chaos/chaos-runner.sh portfolio
```

### Tests individuales
```bash
./scripts/chaos/chaos-pod-kill.sh portfolio frontend
./scripts/chaos/chaos-network-latency.sh portfolio chatbot 500 60
./scripts/chaos/chaos-cpu-stress.sh portfolio backend 2 60
```

## Troubleshooting

### Pods en CrashLoopBackOff
```bash
kubectl logs <pod-name> -n portfolio --previous
kubectl describe pod <pod-name> -n portfolio
```

### Pods Pending
```bash
kubectl describe pod <pod-name> -n portfolio | grep -A5 Events
kubectl top nodes
```

### Service unreachable
```bash
kubectl get svc -n portfolio
kubectl get ingress -n portfolio
kubectl get networkpolicy -n portfolio
```

### Ollama no responde
```bash
kubectl logs deployment/ollama -n portfolio
kubectl exec -it deployment/chatbot -n portfolio -- curl http://ollama:11434/
```

### TLS no funciona
```bash
kubectl get certificate -n portfolio
kubectl describe certificate portfolio-tls -n portfolio
kubectl get challenges -A
```

## Comandos Útiles

```bash
# Ver estado del cluster
kubectl get nodes
kubectl get pods -A

# Ver logs
kubectl logs -f deployment/frontend -n portfolio
kubectl logs -f deployment/backend -n portfolio
kubectl logs -f deployment/chatbot -n portfolio

# Reiniciar una app
kubectl rollout restart deployment/frontend -n portfolio

# Ver métricas
kubectl top nodes
kubectl top pods -n portfolio

# Verificar health
./scripts/health-check.sh

# Teardown completo
./scripts/teardown.sh
```
# Portfolio SRE — Infrastructure as Code

Proyecto de portafolio profesional como Site Reliability Engineer. La infraestructura del portafolio demuestra en vivo capacidades de resiliencia, alta disponibilidad y automatización.

## Arquitectura

```
localhost → k3s (single-node) → MetalLB → NGINX Ingress → Apps
           ↓
           ArgoCD (GitOps)
           Prometheus + Grafana + Loki (Observabilidad)
           cert-manager (TLS automático)
           Cloudflare Tunnel (Acceso público)
```

## Stack

| Capa | Tecnología |
|------|-----------|
| Kubernetes | K3s (single-node) |
| GitOps | ArgoCD |
| Ingress | NGINX Ingress Controller |
| TLS | cert-manager + Let's Encrypt (DNS-01) |
| LoadBalancer | MetalLB (L2) |
| Observability | Prometheus + Grafana + Loki + Tempo |
| Acceso público | Cloudflare Tunnel |
| Frontend | Next.js + Tailwind CSS |
| Backend API | Go (gin/echo) |
| Chatbot | Python FastAPI + Ollama (Phi-3 Mini) |

## Estructura del Repositorio

```
portfolio/
├── ansible/              # Playbooks para provisioning
│   ├── inventory/
│   ├── playbooks/
│   └── ansible.cfg
├── k8s/                  # Manifiestos Kubernetes
│   ├── bootstrap/        # Namespace, cert-manager, TLS
│   ├── apps/             # Frontend, Backend, Chatbot
│   └── infrastructure/   # Ingress, Monitoring, ArgoCD
├── frontend/             # Next.js app
├── backend/              # Go API
├── chatbot/              # Python FastAPI + RAG
├── monitoring/           # Dashboards, alerts
├── docs/                 # ADRs
└── scripts/              # Bootstrap, teardown, health-check
```

## Quick Start

### Prerrequisitos

- Ubuntu 22.04+ (o similar)
- 8GB+ RAM recomendado
- Dominio público con DNS en Cloudflare

### 1. Bootstrap del Cluster

```bash
# Instalar dependencias
sudo apt update && sudo apt install -y ansible curl git

# Clonar repo
git clone https://github.com/YOUR_USER/portfolio.git
cd portfolio

# Ejecutar bootstrap completo
sudo ./scripts/bootstrap.sh
```

### 2. Configurar Cloudflare Tunnel

```bash
./scripts/setup-tunnel.sh
```

### 3. Verificar Estado

```bash
./scripts/health-check.sh
```

## Acceso a Servicios

| Servicio | URL |
|----------|-----|
| ArgoCD | https://argocd.YOUR_DOMAIN.com |
| Grafana | https://grafana.YOUR_DOMAIN.com |
| Prometheus | https://prometheus.YOUR_DOMAIN.com |
| Portafolio | https://YOUR_DOMAIN.com |

## Comandos Útiles

```bash
# Ver estado del cluster
kubectl get nodes
kubectl get pods -A

# Ver logs de un pod
kubectl logs -f deployment/frontend -n portfolio

# Acceder a ArgoCD
argocd login argocd.YOUR_DOMAIN.com

# Reiniciar un deployment
kubectl rollout restart deployment/frontend -n portfolio

# Ver métricas
kubectl top nodes
kubectl top pods -A

# Health check completo
./scripts/health-check.sh

# Teardown completo
./scripts/teardown.sh
```

## Licencia

MIT
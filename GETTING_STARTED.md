# Getting Started — Portfolio SRE

Guía paso a paso para inicializar y desplegar el portafolio SRE desde cero, incluyendo un recorrido end-to-end completo.

---

## Tabla de Contenidos

1. [Prerrequisitos](#prerrequisitos)
2. [Paso 0: Preparación del Repositorio](#paso-0-preparación-del-repositorio)
3. [Paso 1: Bootstrap de la Infraestructura](#paso-1-bootstrap-de-la-infraestructura)
4. [Paso 2: Configuración de TLS y DNS](#paso-2-configuración-de-tls-y-dns)
5. [Paso 3: Configuración de Cloudflare Tunnel](#paso-3-configuración-de-cloudflare-tunnel)
6. [Paso 4: Despliegue de las Aplicaciones](#paso-4-despliegue-de-las-aplicaciones)
7. [Paso 5: Configuración de Ollama y el Chatbot](#paso-5-configuración-de-ollama-y-el-chatbot)
8. [Paso 6: Verificación End-to-End](#paso-6-verificación-end-to-end)
9. [Comandos Útiles](#comandos-útiles)
10. [Troubleshooting](#troubleshooting)

---

## Prerrequisitos

### Hardware
- **CPU:** 4 cores o más
- **RAM:** 16 GB recomendados (8 GB para el cluster + 8 GB para Ollama)
- **Disco:** 50 GB libres
- **Red:** Conexión a internet

### Software
- Ubuntu 22.04+ (o cualquier distro Linux con `systemd`)
- `curl`, `git`, `ansible`
- Cuenta en Cloudflare con un dominio registrado

### Credenciales
- API Token de Cloudflare con permisos: `Zone.Zone`, `Zone.DNS`
- Cuenta de GitHub para el repositorio y Container Registry

---

## Paso 0: Preparación del Repositorio

### 1. Clonar el repositorio

```bash
git clone https://github.com/YOUR_USER/portfolio.git
cd portfolio
```

### 2. Reemplazar placeholders

Ejecuta estos comandos para reemplazar los valores de ejemplo por los tuyos:

```bash
# Reemplaza con tu dominio
find . -type f \( -name "*.yaml" -o -name "*.yml" -o -name "*.json" -o -name "*.md" -o -name "*.sh" \) | \
  xargs sed -i 's/YOUR_DOMAIN.com/mi-dominio.com/g'

# Reemplaza con tu usuario de GitHub
find . -type f \( -name "*.yaml" -o -name "*.yml" -o -name "*.json" -o -name "*.md" \) | \
  xargs sed -i 's/YOUR_USER/mi-usuario/g'

# Reemplaza con tu email
find . -type f \( -name "*.yaml" -o -name "*.yml" \) | \
  xargs sed -i 's/YOUR_EMAIL@example.com/mi-email@example.com/g'
```

> **Nota:** `YOUR_CLOUDFLARE_API_TOKEN` no se reemplaza automáticamente. Se configura en el Paso 2.

### 3. Subir a GitHub

```bash
git add .
git commit -m "chore: configure domain and user placeholders"
git push origin main
```

---

## Paso 1: Bootstrap de la Infraestructura

Este paso instala K3s, MetalLB, NGINX Ingress, cert-manager, ArgoCD y el stack de monitoreo.

```bash
sudo ./scripts/bootstrap.sh
```

El script ejecuta:

1. Verifica que `ansible`, `kubectl`, `helm` y `jq` estén instalados.
2. Ejecuta los playbooks de Ansible en `ansible/playbooks/site.yml`.
3. Aplica los manifiestos base de `k8s/bootstrap/`.
4. Copia el `kubeconfig` al directorio del usuario.
5. Verifica que el cluster esté funcionando.

Durante la ejecución verás la instalación de:

- **K3s** (single-node Kubernetes)
- **MetalLB** (LoadBalancer on-prem)
- **NGINX Ingress Controller**
- **cert-manager** (TLS automático)
- **ArgoCD** (GitOps)
- **kube-prometheus-stack** (Prometheus + Grafana + Loki)

> **Duración estimada:** 5-10 minutos dependiendo de la conexión.

### Verificar estado

```bash
./scripts/health-check.sh
```

Deberías ver todos los servicios en estado `Running`.

---

## Paso 2: Configuración de TLS y DNS

### 1. Crear el secreto de Cloudflare

```bash
kubectl create secret generic cloudflare-api-token \
  -n cert-manager \
  --from-literal=api-token=TU_CLOUDFLARE_API_TOKEN
```

### 2. Aplicar el certificado

```bash
kubectl apply -f k8s/bootstrap/certificate.yaml
```

### 3. Verificar que el certificado se emita

```bash
kubectl get certificate -n portfolio
kubectl describe certificate portfolio-tls -n portfolio
```

> Si el certificado está en estado `Ready`, TLS está configurado correctamente.

---

## Paso 3: Configuración de Cloudflare Tunnel

Cloudflare Tunnel expone tu infraestructura local a internet sin abrir puertos en el router.

```bash
./scripts/setup-tunnel.sh
```

Este script:

1. Instala `cloudflared`.
2. Abre un navegador para autenticar con Cloudflare.
3. Crea un túnel llamado `portfolio-sre`.
4. Genera el archivo `~/.cloudflared/config.yml`.

### Configurar el túnel

Edita `~/.cloudflared/config.yml`:

```yaml
tunnel: TU_TUNNEL_ID
credentials-file: /home/TU_USUARIO/.cloudflared/TU_TUNNEL_ID.json

ingress:
  - hostname: mi-dominio.com
    service: https://localhost:443
    originRequest:
      noTLSVerify: false
  - hostname: "*.mi-dominio.com"
    service: https://localhost:443
    originRequest:
      noTLSVerify: false
  - service: http_status:404
```

### Rutear DNS

```bash
cloudflared tunnel route dns portfolio-sre mi-dominio.com
cloudflared tunnel route dns portfolio-sre api.mi-dominio.com
cloudflared tunnel route dns portfolio-sre chatbot.mi-dominio.com
cloudflared tunnel route dns portfolio-sre argocd.mi-dominio.com
cloudflared tunnel route dns portfolio-sre grafana.mi-dominio.com
cloudflared tunnel route dns portfolio-sre status.mi-dominio.com
```

### Iniciar el túnel

```bash
# Opción A: En primer plano (para pruebas)
cloudflared tunnel run portfolio-sre

# Opción B: Como servicio systemd (recomendado)
sudo cloudflared service install
sudo systemctl enable --now cloudflared
```

---

## Paso 4: Despliegue de las Aplicaciones

### 1. Configurar ArgoCD

Obtén la contraseña inicial:

```bash
kubectl -n argocd get secret argocd-initial-admin-secret \
  -o jsonpath="{.data.password}" | base64 -d
```

Inicia sesión:

```bash
argocd login argocd.mi-dominio.com
```

### 2. Aplicar el proyecto y la aplicación raíz

```bash
kubectl apply -f k8s/infrastructure/argocd/project.yaml
kubectl apply -f k8s/infrastructure/argocd/root-app.yaml
```

### 3. Sincronizar aplicaciones

```bash
argocd app sync portfolio-root
```

O sincroniza desde la UI de ArgoCD en:

```
https://argocd.mi-dominio.com
```

### 4. Verificar pods de aplicaciones

```bash
kubectl get pods -n portfolio
```

Deberías ver:

- `frontend-*` (2 pods)
- `backend-*` (2 pods)
- `chatbot-*` (2 pods)
- `ollama-*` (1 pod)

---

## Paso 5: Configuración de Ollama y el Chatbot

### 1. Esperar a que Ollama esté listo

```bash
kubectl wait --for=condition=Ready pods -l app.kubernetes.io/name=ollama \
  -n portfolio --timeout=300s
```

### 2. Descargar los modelos

```bash
kubectl apply -f k8s/apps/chatbot/ollama-init-job.yaml
```

Monitorea el progreso:

```bash
kubectl logs -f job/ollama-init-models -n portfolio
```

### 3. Verificar modelos disponibles

```bash
kubectl exec -it deployment/ollama -n portfolio -- ollama list
```

Deberías ver:

- `phi3:mini`
- `nomic-embed-text`

### 4. Probar el chatbot

```bash
# Health check
curl https://chatbot.mi-dominio.com/health

# Chat simple
curl -X POST https://chatbot.mi-dominio.com/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What is your SRE experience?"}'

# Chat con streaming
curl -X POST https://chatbot.mi-dominio.com/chat/stream \
  -H "Content-Type: application/json" \
  -d '{"message": "Tell me about your Kubernetes projects"}'
```

---

## Paso 6: Verificación End-to-End

### 1. Portafolio accesible

Abre en navegador:

```
https://mi-dominio.com
```

Deberías ver:

- Hero con uptime en vivo
- Sección About
- Proyectos SRE
- Dashboard de observabilidad
- Chatbot interactivo
- Formulario de contacto

### 2. API Backend

```bash
curl https://api.mi-dominio.com/healthz
curl https://api.mi-dominio.com/api/portfolio/summary
```

### 3. Métricas de Prometheus

```bash
curl https://prometheus.mi-dominio.com
```

### 4. Grafana

```
https://grafana.mi-dominio.com
```

Credenciales:

- **Usuario:** `admin`
- **Contraseña:** `portfolio-sre`

Dashboards disponibles:

- **SRE Overview**
- **Applications**
- **Infrastructure**

### 5. Status Page (Uptime Kuma)

```
https://status.mi-dominio.com
```

Configura los monitores siguiendo `monitoring/uptime-kuma/monitors.yaml`.

### 6. ArgoCD Sync

```
https://argocd.mi-dominio.com
```

Verifica que la aplicación `portfolio-root` esté `Synced` y `Healthy`.

### 7. Prueba de resiliencia

Ejecuta un chaos test para validar self-healing:

```bash
./scripts/chaos/chaos-pod-kill.sh portfolio frontend
```

El pod debería eliminarse y recrearse automáticamente.

### 8. Flujo completo de contacto

1. Ve a `https://mi-dominio.com`
2. Navega a la sección **Contact**
3. Envía un mensaje
4. Verifica que llegue a tu webhook de Discord (si configuraste `DISCORD_WEBHOOK_URL` en el backend)

---

## Comandos Útiles

```bash
# Estado del cluster
kubectl get nodes
kubectl get pods -A

# Logs de aplicaciones
kubectl logs -f deployment/frontend -n portfolio
kubectl logs -f deployment/backend -n portfolio
kubectl logs -f deployment/chatbot -n portfolio
kubectl logs -f deployment/ollama -n portfolio

# Reiniciar una aplicación
kubectl rollout restart deployment/frontend -n portfolio

# Métricas
kubectl top nodes
kubectl top pods -n portfolio

# Health check completo
./scripts/health-check.sh

# Backup
sudo ./scripts/backup-cluster.sh

# Chaos testing
./scripts/chaos/chaos-runner.sh portfolio

# Teardown (conservar backups)
sudo ./scripts/teardown.sh

# Teardown completo (eliminar todo)
sudo ./scripts/full-teardown.sh
```

---

## Troubleshooting

### No puedo acceder al portafolio

```bash
# Verifica Ingress
kubectl get ingress -A

# Verifica certificados
kubectl get certificate -A

# Verifica túnel de Cloudflare
sudo systemctl status cloudflared
cloudflared tunnel info portfolio-sre
```

### Pods en estado `Pending`

```bash
kubectl describe pod <pod-name> -n portfolio | tail -30
kubectl top nodes
```

### Ollama no responde

```bash
kubectl logs deployment/ollama -n portfolio
kubectl exec -it deployment/chatbot -n portfolio -- curl http://ollama:11434/
```

### Chatbot devuelve errores

```bash
kubectl logs deployment/chatbot -n portfolio --tail=100
```

Verifica que los modelos estén descargados:

```bash
kubectl exec -it deployment/ollama -n portfolio -- ollama list
```

### cert-manager no emite certificados

```bash
kubectl get certificate -n portfolio
kubectl describe certificate portfolio-tls -n portfolio
kubectl get challenges -A
kubectl logs deployment/cert-manager -n cert-manager
```

### ArgoCD no sincroniza

```bash
argocd app get portfolio-root
argocd app sync portfolio-root
kubectl logs deployment/argocd-server -n argocd
```

---

## Arquitectura Final

```
Internet
   │
   ▼
Cloudflare Tunnel
   │
   ▼
localhost:443 (NGINX Ingress)
   │
   ├──► https://mi-dominio.com      → Frontend (Next.js)
   ├──► https://api.mi-dominio.com  → Backend (Go API)
   ├──► https://chatbot.mi-dominio.com → Chatbot (FastAPI + Ollama)
   ├──► https://argocd.mi-dominio.com  → ArgoCD (GitOps)
   ├──► https://grafana.mi-dominio.com → Grafana (Observability)
   └──► https://status.mi-dominio.com  → Uptime Kuma
```

---

## Siguientes Pasos

Una vez que todo funcione:

1. Reemplaza el contenido del portafolio con tu información real.
2. Agrega tus propios proyectos SRE en `frontend/src/components/Projects.tsx`.
3. Actualiza los documentos RAG en `chatbot/app/document_loader.py`.
4. Configura alertas reales en AlertManager.
5. Ejecuta los chaos tests periódicamente.
6. Revisa y actualiza los runbooks según incidentes reales.

---

**¡Listo! Tu portafolio SRE está en producción.**

# ADR-001: Single-Node K3s for Portfolio Infrastructure

## Status
Accepted

## Context
Need to deploy a professional SRE portfolio that demonstrates infrastructure skills while running on local hardware. Must balance between demonstrating enterprise-grade patterns and practical constraints of a single machine.

## Decision
Use K3s as a single-node Kubernetes cluster for all workloads.

## Consequences

### Positive
- Lightweight Kubernetes distribution optimized for edge/IoT
- Single binary installation, minimal resource overhead
- Built-in etcd (or SQLite for single-node)
- Native Helm and Traefik support
- Easy backup/restore with etcd snapshots

### Negative
- No multi-node HA (single point of failure at node level)
- Cannot demonstrate real cross-node scheduling
- Resource contention between system and application pods

### Mitigations
- Use PodDisruptionBudgets to demonstrate HA patterns
- Implement self-healing at pod level
- Use chaos testing to simulate failure scenarios
- Document multi-node architecture for reference

---

# ADR-002: GitOps with ArgoCD

## Status
Accepted

## Context
Need automated, auditable deployments that demonstrate GitOps best practices. Infrastructure changes should be version-controlled and declarative.

## Decision
Use ArgoCD as the GitOps controller with ApplicationSet for automated sync.

## Consequences

### Positive
- Declarative, version-controlled deployments
- Automatic sync with self-healing
- Visual dashboard for deployment status
- Rollback capabilities built-in
- Demonstrates enterprise GitOps patterns

### Negative
- Additional resource consumption (~200MB RAM)
- Requires GitHub repository access from cluster
- Initial setup complexity

### Mitigations
- Use lightweight ArgoCD configuration
- Configure webhook for faster sync
- Document setup process in deployment guide

---

# ADR-003: Local LLM with Ollama for Chatbot

## Status
Accepted

## Context
Portfolio needs an AI chatbot to interact with visitors. Using external LLM APIs introduces cost, latency, and data privacy concerns. Must demonstrate self-sufficiency.

## Decision
Use Ollama with Phi-3 Mini (3.8B) model running locally on CPU.

## Consequences

### Positive
- Zero API costs
- Complete data privacy (no data leaves the server)
- Demonstrates local AI deployment skills
- No internet dependency for chatbot functionality
- Customizable model behavior

### Negative
- Higher latency than cloud APIs (~2-5s vs ~0.5s)
- Limited model capability compared to larger models
- CPU-only inference is slower than GPU
- Requires 6-8GB RAM for model

### Mitigations
- Implement streaming responses for perceived performance
- Use RAG to improve response quality
- Circuit breaker pattern for model unavailability
- Pre-load models to avoid cold starts

---

# ADR-004: Observability-First Architecture

## Status
Accepted

## Context
As an SRE portfolio, observability is a core differentiator. Must demonstrate full-stack monitoring with actionable insights.

## Decision
Implement comprehensive observability with Prometheus (metrics), Grafana (dashboards), Loki (logs), and Tempo (traces).

## Consequences

### Positive
- Complete visibility into system behavior
- SLO-based monitoring with error budget tracking
- Demonstrates enterprise observability patterns
- Public dashboards showcase skills
- Enables data-driven decision making

### Negative
- Significant resource consumption (~1GB RAM)
- Storage requirements for metrics and logs
- Complexity of maintaining multiple tools

### Mitigations
- Use kube-prometheus-stack for integrated deployment
- Configure appropriate retention periods
- Use recording rules for efficient querying
- Monitor monitoring stack itself

---

# ADR-005: Cloudflare Tunnel for Public Access

## Status
Accepted

## Context
Portfolio needs public access without exposing the home network. Traditional port forwarding is insecure and unreliable.

## Decision
Use Cloudflare Tunnel (cloudflared) for secure public access.

## Consequences

### Positive
- No port forwarding required
- Built-in DDoS protection
- TLS termination at Cloudflare edge
- DNS management integrated
- Free tier sufficient for portfolio

### Negative
- Dependency on Cloudflare service
- Adds latency (one extra hop)
- Requires Cloudflare account and domain

### Mitigations
- Document alternative access methods (Tailscale, WireGuard)
- Cache static assets locally
- Use Cloudflare's edge caching for performance
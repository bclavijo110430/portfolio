from langchain_community.document_loaders.base import BaseLoader
from langchain_core.documents import Document


class PortfolioLoader(BaseLoader):
    """Load portfolio documents for RAG pipeline."""

    def __init__(self):
        super().__init__()

    def load(self) -> list[Document]:
        documents = []

        # ========== Experience ==========
        documents.extend([
            Document(
                page_content="Site Reliability Engineer with hands-on experience designing, building, and maintaining resilient distributed systems. Specialized in Kubernetes orchestration, infrastructure automation, and full-stack observability. Passionate about eliminating toil and building self-healing systems that operate at scale.",
                metadata={"category": "experience", "topic": "overview", "importance": "high"},
            ),
            Document(
                page_content="Deep expertise in GitOps workflows using ArgoCD for continuous deployment to Kubernetes clusters. Proficient in GitHub Actions for CI/CD pipeline orchestration, Helm chart development, and Kustomize overlays for environment-specific configurations. Implemented canary deployments and automated rollback strategies reducing deployment risk by 90%.",
                metadata={"category": "experience", "topic": "gitops", "importance": "high"},
            ),
            Document(
                page_content="Strong automation engineering skills using Python, Go, and Bash. Built comprehensive self-healing infrastructure that automatically detects and remediates common failure modes. Developed runbook automation that reduced mean time to resolution (MTTR) from 30 minutes to under 5 minutes. Created custom Kubernetes operators for workload-specific automation.",
                metadata={"category": "experience", "topic": "automation", "importance": "high"},
            ),
            Document(
                page_content="DevSecOps practitioner with experience implementing security-first practices in cloud-native environments. Proficient in RBAC configuration, NetworkPolicy enforcement, secrets management with external-secrets operator, vulnerability scanning with Trivy, and OPA/Gatekeeper policy enforcement. Conducted security audits and implemented compliance frameworks for Kubernetes clusters.",
                metadata={"category": "experience", "topic": "security", "importance": "medium"},
            ),
            Document(
                page_content="Experience with on-premise and hybrid cloud infrastructure. Skilled in K3s lightweight Kubernetes distribution for edge and homelab deployments. Proficient in MetalLB for bare-metal load balancing, Longhorn for distributed storage, and Traefik/NGINX for ingress management. Designed multi-node clusters with proper failure domain separation.",
                metadata={"category": "experience", "topic": "infrastructure", "importance": "high"},
            ),
        ])

        # ========== Skills ==========
        documents.extend([
            Document(
                page_content="Kubernetes expertise: cluster administration, pod scheduling, resource management, service mesh (Istio/Linkerd), Helm chart development, Kustomize configurations, RBAC, NetworkPolicies, PodSecurityPolicies, storage classes, and persistent volumes. Experience with K3s, EKS, AKS, and GKE distributions.",
                metadata={"category": "skills", "topic": "kubernetes", "importance": "high"},
            ),
            Document(
                page_content="Observability and monitoring stack: Prometheus for metrics collection and alerting, Grafana for visualization and dashboards, Loki for log aggregation, Tempo for distributed tracing, OpenTelemetry for instrumentation. Designed SLO-based monitoring with error budget tracking and automated alerting.",
                metadata={"category": "skills", "topic": "monitoring", "importance": "high"},
            ),
            Document(
                page_content="Infrastructure as Code: Terraform for cloud resource provisioning, Ansible for configuration management and node bootstrapping, Pulumi for programmatic infrastructure. Experience with declarative infrastructure management and drift detection.",
                metadata={"category": "skills", "topic": "iac", "importance": "high"},
            ),
            Document(
                page_content="Programming and scripting: Python for automation and tooling, Go for high-performance services and CLI tools, Bash for system administration. Experience with FastAPI, Gin, and standard library HTTP servers. Proficient in developing operators and controllers for Kubernetes.",
                metadata={"category": "skills", "topic": "programming", "importance": "medium"},
            ),
            Document(
                page_content="Container and registry management: Docker for containerization, Harbor for private registry, containerd as CRI. Multi-stage builds, image scanning, and registry mirroring for air-gapped environments.",
                metadata={"category": "skills", "topic": "containers", "importance": "medium"},
            ),
        ])

        # ========== Projects ==========
        documents.extend([
            Document(
                page_content="Project: Self-Healing K3s Cluster. Designed and deployed a single-node Kubernetes cluster with automated self-healing capabilities. Implemented ArgoCD for GitOps-based continuous deployment, MetalLB for bare-metal load balancing, and cert-manager for automatic TLS certificate management. Achieved 99.99% uptime with automated pod restarts, resource management, and failure detection.",
                metadata={"category": "project", "topic": "cluster", "importance": "high"},
            ),
            Document(
                page_content="Project: Full-Stack Observability Pipeline. Built a comprehensive monitoring stack with Prometheus for metrics, Grafana for dashboards, Loki for centralized logging, and Tempo for distributed tracing. Custom SLO dashboards with automated alerting reduced mean time to detection (MTTD) to under 30 seconds. Implemented recording rules for efficient querying and reduced alert noise by 80%.",
                metadata={"category": "project", "topic": "observability", "importance": "high"},
            ),
            Document(
                page_content="Project: GitOps Deployment Pipeline. Created fully automated CI/CD pipeline using GitHub Actions for build and test, container scanning with Trivy for security, and ArgoCD for GitOps-based Kubernetes deployments. Build time under 5 minutes with automated rollback capabilities. Implemented canary deployment strategy for zero-downtime releases.",
                metadata={"category": "project", "topic": "gitops-pipeline", "importance": "high"},
            ),
            Document(
                page_content="Project: AI-Powered SRE Assistant. Developed a local LLM chatbot using Ollama with Phi-3 Mini model and RAG (Retrieval-Augmented Generation) pipeline for incident response queries, runbook access, and infrastructure documentation. Runs entirely on-premise with zero external API costs. Uses ChromaDB for vector storage and LangChain for orchestration.",
                metadata={"category": "project", "topic": "chatbot", "importance": "high"},
            ),
        ])

        # ========== Methodology ==========
        documents.extend([
            Document(
                page_content="SRE methodology: embrace risk and manage error budgets. Set SLO targets (99.95% availability), track SLIs (latency, throughput, error rate), and use error budgets to balance reliability with feature velocity. When error budget is consumed, shift focus from features to reliability improvements.",
                metadata={"category": "methodology", "topic": "slo", "importance": "high"},
            ),
            Document(
                page_content="Incident response best practices: structured incident commander role, clear escalation paths, real-time communication channels, post-incident reviews (blameless postmortems), and action item tracking. Reduced MTTR through automated runbooks and pre-defined response procedures.",
                metadata={"category": "methodology", "topic": "incident", "importance": "high"},
            ),
            Document(
                page_content="Toil reduction philosophy: identify repetitive manual tasks, measure their cost, and systematically automate them. Prioritize automation based on frequency, error-proneness, and time savings. Document automated processes and maintain them as code.",
                metadata={"category": "methodology", "topic": "toil", "importance": "medium"},
            ),
        ])

        # ========== Contact ==========
        documents.extend([
            Document(
                page_content="To get in touch, use the contact form on this portfolio website, or reach out via email, GitHub, or LinkedIn. Available for consulting engagements, full-time SRE positions, and collaboration on open-source DevOps/SRE projects. Open to discussing infrastructure challenges and reliability engineering approaches.",
                metadata={"category": "contact", "topic": "general", "importance": "medium"},
            ),
        ])

        return documents

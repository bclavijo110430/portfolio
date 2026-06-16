import { ExternalLink, GitBranch, Activity, Shield, Cpu } from 'lucide-react';

const projects = [
  {
    title: 'Self-Healing K3s Cluster',
    description:
      'Single-node Kubernetes cluster with automated self-healing, GitOps deployment via ArgoCD, and full observability stack.',
    metrics: [
      { label: 'Uptime', value: '99.99%' },
      { label: 'Deploy Freq', value: '~10/day' },
      { label: 'MTTR', value: '<3min' },
    ],
    tags: ['K3s', 'ArgoCD', 'Prometheus', 'MetalLB'],
    icon: Activity,
    color: 'border-sre-green/30 hover:shadow-[0_0_30px_rgba(0,212,170,0.1)]',
  },
  {
    title: 'Observability Pipeline',
    description:
      'Complete observability stack: metrics (Prometheus), logs (Loki), traces (Tempo), with custom Grafana dashboards and SLO tracking.',
    metrics: [
      { label: 'SLO Coverage', value: '100%' },
      { label: 'Alert Noise', value: '-80%' },
      { label: 'MTTD', value: '<30s' },
    ],
    tags: ['Prometheus', 'Grafana', 'Loki', 'Tempo'],
    icon: Shield,
    color: 'border-sre-blue/30 hover:shadow-[0_0_30px_rgba(14,165,233,0.1)]',
  },
  {
    title: 'GitOps Deployment Pipeline',
    description:
      'Fully automated CI/CD pipeline with GitHub Actions, container scanning, and ArgoCD-based GitOps deployments with canary strategy.',
    metrics: [
      { label: 'Build Time', value: '<5min' },
      { label: 'Rollback', value: '<1min' },
      { label: 'Success Rate', value: '99.8%' },
    ],
    tags: ['GitHub Actions', 'Docker', 'ArgoCD', 'Trivy'],
    icon: GitBranch,
    color: 'border-sre-purple/30 hover:shadow-[0_0_30px_rgba(168,85,247,0.1)]',
  },
  {
    title: 'AI-Powered SRE Assistant',
    description:
      'Local LLM chatbot (Ollama + Phi-3) with RAG pipeline for incident response, runbook queries, and infrastructure documentation.',
    metrics: [
      { label: 'Latency', value: '<2s' },
      { label: 'Accuracy', value: '92%' },
      { label: 'Cost', value: '$0' },
    ],
    tags: ['Python', 'FastAPI', 'Ollama', 'ChromaDB'],
    icon: Cpu,
    color: 'border-sre-green/30 hover:shadow-[0_0_30px_rgba(0,212,170,0.1)]',
  },
];

export function Projects() {
  return (
    <section id="projects" className="py-24 px-4 bg-sre-darker/50">
      <div className="max-w-6xl mx-auto">
        <div className="text-center mb-16">
          <span className="font-mono text-sm text-sre-blue mb-4 block">
            $ ls /projects --highlight
          </span>
          <h2 className="text-4xl font-bold text-gray-100 mb-4">
            SRE Projects
          </h2>
          <p className="text-gray-400 max-w-2xl mx-auto text-lg">
            Each project demonstrates reliability engineering principles in
            action.
          </p>
        </div>

        <div className="grid md:grid-cols-2 gap-6">
          {projects.map((project) => (
            <div
              key={project.title}
              className={`group p-6 rounded-xl bg-sre-card border ${project.color} transition-all duration-300`}
            >
              <div className="flex items-start justify-between mb-4">
                <project.icon className="w-8 h-8 text-sre-green" />
                <ExternalLink className="w-4 h-4 text-gray-600 group-hover:text-sre-green transition-colors cursor-pointer" />
              </div>

              <h3 className="text-xl font-bold text-gray-100 mb-2">
                {project.title}
              </h3>
              <p className="text-gray-400 text-sm mb-4 leading-relaxed">
                {project.description}
              </p>

              <div className="flex gap-4 mb-4">
                {project.metrics.map((metric) => (
                  <div key={metric.label}>
                    <div className="font-mono text-xs text-gray-500">
                      {metric.label}
                    </div>
                    <div className="font-mono font-bold text-sre-green text-sm">
                      {metric.value}
                    </div>
                  </div>
                ))}
              </div>

              <div className="flex flex-wrap gap-2">
                {project.tags.map((tag) => (
                  <span
                    key={tag}
                    className="px-2 py-1 text-xs font-mono rounded bg-sre-darker text-gray-400 border border-sre-border"
                  >
                    {tag}
                  </span>
                ))}
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
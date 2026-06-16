import {
  Cloud,
  Container,
  GitBranch,
  Monitor,
  Shield,
  Terminal,
} from 'lucide-react';

const skills = [
  {
    icon: Cloud,
    title: 'Cloud & Infrastructure',
    description:
      'Kubernetes, Docker, Terraform, Ansible. Designing resilient on-premise and hybrid infrastructure.',
    color: 'text-sre-green',
  },
  {
    icon: Monitor,
    title: 'Observability',
    description:
      'Prometheus, Grafana, Loki, Tempo, OpenTelemetry. Full-stack monitoring with actionable SLOs.',
    color: 'text-sre-blue',
  },
  {
    icon: GitBranch,
    title: 'GitOps & CI/CD',
    description:
      'ArgoCD, GitHub Actions, Helm, Kustomize. Automated deployments with rollback capabilities.',
    color: 'text-sre-purple',
  },
  {
    icon: Shield,
    title: 'Security & Compliance',
    description:
      'DevSecOps practices, RBAC, NetworkPolicies, secrets management, vulnerability scanning.',
    color: 'text-sre-green',
  },
  {
    icon: Terminal,
    title: 'Automation',
    description:
      'Python, Go, Bash. Building self-healing systems and automating toil out of operations.',
    color: 'text-sre-blue',
  },
  {
    icon: Container,
    title: 'Container Orchestration',
    description:
      'K3s, EKS, AKS. Pod scheduling, resource management, service mesh, and cluster operations.',
    color: 'text-sre-purple',
  },
];

export function About() {
  return (
    <section id="about" className="py-24 px-4">
      <div className="max-w-6xl mx-auto">
        <div className="text-center mb-16">
          <span className="font-mono text-sm text-sre-green mb-4 block">
            $ whoami
          </span>
          <h2 className="text-4xl font-bold text-gray-100 mb-4">
            About Me
          </h2>
          <p className="text-gray-400 max-w-2xl mx-auto text-lg">
            SRE passionate about building reliable systems. I believe in
            measuring everything, automating everything, and learning from every
            incident.
          </p>
        </div>

        <div className="grid md:grid-cols-2 lg:grid-cols-3 gap-6">
          {skills.map((skill) => (
            <div
              key={skill.title}
              className="group p-6 rounded-xl bg-sre-card border border-sre-border hover:border-sre-green/30 transition-all duration-300 hover:shadow-[0_0_20px_rgba(0,212,170,0.05)]"
            >
              <skill.icon
                className={`w-8 h-8 ${skill.color} mb-4 group-hover:scale-110 transition-transform`}
              />
              <h3 className="text-lg font-semibold text-gray-100 mb-2">
                {skill.title}
              </h3>
              <p className="text-gray-400 text-sm leading-relaxed">
                {skill.description}
              </p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
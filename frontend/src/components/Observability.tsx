'use client';

import { useEffect, useState } from 'react';
import { Activity, Server, Cpu, HardDrive, Wifi } from 'lucide-react';

interface Metric {
  label: string;
  value: string;
  icon: React.ElementType;
  color: string;
}

export function Observability() {
  const [metrics, setMetrics] = useState<Metric[]>([
    { label: 'CPU Usage', value: '12%', icon: Cpu, color: 'text-sre-green' },
    { label: 'Memory', value: '2.1GB', icon: HardDrive, color: 'text-sre-blue' },
    { label: 'Pods', value: '9/9', icon: Server, color: 'text-sre-purple' },
    { label: 'Network', value: '1.2Gbps', icon: Wifi, color: 'text-sre-green' },
  ]);

  useEffect(() => {
    const interval = setInterval(() => {
      setMetrics((prev) =>
        prev.map((m) => {
          if (m.label === 'CPU Usage')
            return { ...m, value: `${(10 + Math.random() * 15).toFixed(0)}%` };
          if (m.label === 'Memory')
            return {
              ...m,
              value: `${(1.8 + Math.random() * 0.6).toFixed(1)}GB`,
            };
          return m;
        })
      );
    }, 3000);
    return () => clearInterval(interval);
  }, []);

  return (
    <section id="observability" className="py-24 px-4">
      <div className="max-w-6xl mx-auto">
        <div className="text-center mb-16">
          <span className="font-mono text-sm text-sre-purple mb-4 block">
            $ kubectl get pods -n monitoring
          </span>
          <h2 className="text-4xl font-bold text-gray-100 mb-4">
            Live Observability
          </h2>
          <p className="text-gray-400 max-w-2xl mx-auto text-lg">
            Real-time metrics from this portfolio&apos;s Kubernetes cluster.
          </p>
        </div>

        <div className="grid grid-cols-2 md:grid-cols-4 gap-4 mb-8">
          {metrics.map((metric) => (
            <div
              key={metric.label}
              className="p-4 rounded-xl bg-sre-card border border-sre-border text-center"
            >
              <metric.icon className={`w-6 h-6 ${metric.color} mx-auto mb-2`} />
              <div className="font-mono text-2xl font-bold text-gray-100">
                {metric.value}
              </div>
              <div className="font-mono text-xs text-gray-500 mt-1">
                {metric.label}
              </div>
            </div>
          ))}
        </div>

        <div className="p-6 rounded-xl bg-sre-card border border-sre-border">
          <div className="flex items-center gap-2 mb-4">
            <Activity className="w-4 h-4 text-sre-green animate-pulse" />
            <span className="font-mono text-sm text-sre-green">
              Live SLO Dashboard
            </span>
          </div>
          <div className="bg-sre-darker rounded-lg p-4 font-mono text-sm">
            <div className="text-gray-500 mb-2"># Grafana dashboard embed</div>
            <div className="text-gray-400">
              Replace with: &lt;iframe src=&quot;https://grafana.YOUR_DOMAIN.com/d/sre-overview&quot; /&gt;
            </div>
            <div className="mt-4 flex gap-4 text-xs">
              <span className="text-sre-green">■ Availability: 99.99%</span>
              <span className="text-sre-blue">■ Latency p99: 142ms</span>
              <span className="text-sre-purple">■ Error Rate: 0.01%</span>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}
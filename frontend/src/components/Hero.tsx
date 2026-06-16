'use client';

import { useEffect, useState } from 'react';
import { ArrowDown, Server, Shield, Zap } from 'lucide-react';

export function Hero() {
  const [uptime, setUptime] = useState('99.99%');

  useEffect(() => {
    const interval = setInterval(() => {
      const random = (99.95 + Math.random() * 0.049).toFixed(2);
      setUptime(`${random}%`);
    }, 5000);
    return () => clearInterval(interval);
  }, []);

  return (
    <section className="relative min-h-screen flex items-center justify-center overflow-hidden">
      <div className="absolute inset-0 bg-[radial-gradient(ellipse_at_center,_var(--tw-gradient-stops))] from-sre-green/5 via-transparent to-transparent" />

      <div className="absolute top-20 left-10 w-72 h-72 bg-sre-green/5 rounded-full blur-3xl animate-pulse-slow" />
      <div className="absolute bottom-20 right-10 w-96 h-96 bg-sre-blue/5 rounded-full blur-3xl animate-pulse-slow delay-1000" />

      <div className="relative z-10 max-w-5xl mx-auto px-4 text-center">
        <div className="inline-flex items-center gap-2 px-4 py-2 rounded-full bg-sre-card border border-sre-border mb-8">
          <span className="w-2 h-2 rounded-full bg-sre-green animate-pulse" />
          <span className="font-mono text-sm text-sre-green">
            Systems Operational
          </span>
        </div>

        <h1 className="text-5xl md:text-7xl font-bold mb-6 leading-tight">
          <span className="text-gray-100">Site Reliability</span>
          <br />
          <span className="text-gradient">Engineer</span>
        </h1>

        <p className="text-xl md:text-2xl text-gray-400 mb-8 max-w-2xl mx-auto">
          Building resilient, observable, and automated infrastructure.
          <br />
          <span className="text-sre-green font-mono text-lg">
            This portfolio runs on Kubernetes.
          </span>
        </p>

        <div className="flex flex-wrap justify-center gap-6 mb-12">
          <div className="flex items-center gap-3 px-5 py-3 rounded-xl bg-sre-card border border-sre-border">
            <Server className="w-5 h-5 text-sre-green" />
            <div className="text-left">
              <div className="font-mono text-xs text-gray-500">UPTIME</div>
              <div className="font-mono font-bold text-sre-green">{uptime}</div>
            </div>
          </div>

          <div className="flex items-center gap-3 px-5 py-3 rounded-xl bg-sre-card border border-sre-border">
            <Shield className="w-5 h-5 text-sre-blue" />
            <div className="text-left">
              <div className="font-mono text-xs text-gray-500">SLO TARGET</div>
              <div className="font-mono font-bold text-sre-blue">99.95%</div>
            </div>
          </div>

          <div className="flex items-center gap-3 px-5 py-3 rounded-xl bg-sre-card border border-sre-border">
            <Zap className="w-5 h-5 text-sre-purple" />
            <div className="text-left">
              <div className="font-mono text-xs text-gray-500">MTTR</div>
              <div className="font-mono font-bold text-sre-purple">&lt;5min</div>
            </div>
          </div>
        </div>

        <a
          href="#about"
          className="inline-flex items-center gap-2 text-gray-500 hover:text-sre-green transition-colors"
        >
          <span className="font-mono text-sm">scroll down</span>
          <ArrowDown className="w-4 h-4 animate-bounce" />
        </a>
      </div>
    </section>
  );
}
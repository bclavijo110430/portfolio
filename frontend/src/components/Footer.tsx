import { Activity } from 'lucide-react';

export function Footer() {
  return (
    <footer className="py-8 px-4 border-t border-sre-border">
      <div className="max-w-6xl mx-auto flex flex-col md:flex-row items-center justify-between gap-4">
        <div className="flex items-center gap-2">
          <Activity className="w-4 h-4 text-sre-green" />
          <span className="font-mono text-sm text-gray-500">
            Built with Kubernetes, Next.js & Ollama
          </span>
        </div>
        <div className="font-mono text-sm text-gray-600">
          &copy; {new Date().getFullYear()} SRE Portfolio. All systems
          operational.
        </div>
      </div>
    </footer>
  );
}
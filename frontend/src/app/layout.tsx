import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'SRE Portfolio | Site Reliability Engineer',
  description:
    'Professional portfolio demonstrating SRE expertise in resilience, high availability, and automation. Built with Kubernetes, GitOps, and observability-first architecture.',
  keywords: [
    'SRE',
    'Site Reliability Engineer',
    'DevOps',
    'Kubernetes',
    'Observability',
    'GitOps',
    'High Availability',
  ],
  openGraph: {
    title: 'SRE Portfolio',
    description: 'Site Reliability Engineering in action',
    type: 'website',
  },
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en" className="dark">
      <body className="min-h-screen bg-sre-darker antialiased">
        {children}
      </body>
    </html>
  );
}
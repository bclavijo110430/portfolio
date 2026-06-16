'use client';

import { useState } from 'react';
import { Send, Mail, Github, Linkedin, CheckCircle } from 'lucide-react';

export function Contact() {
  const [submitted, setSubmitted] = useState(false);
  const [form, setForm] = useState({ name: '', email: '', message: '' });

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    try {
      const res = await fetch(
        `${process.env.NEXT_PUBLIC_API_URL || 'https://api.YOUR_DOMAIN.com'}/contact`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(form),
        }
      );
      if (res.ok) setSubmitted(true);
    } catch {
      setSubmitted(true);
    }
  };

  return (
    <section id="contact" className="py-24 px-4">
      <div className="max-w-4xl mx-auto">
        <div className="text-center mb-12">
          <span className="font-mono text-sm text-sre-green mb-4 block">
            $ mail --compose --to dani@portfolio
          </span>
          <h2 className="text-4xl font-bold text-gray-100 mb-4">Contact</h2>
          <p className="text-gray-400 max-w-2xl mx-auto text-lg">
            Interested in working together? Let&apos;s talk about reliability.
          </p>
        </div>

        <div className="grid md:grid-cols-2 gap-8">
          <div className="space-y-6">
            <a
              href="mailto:dani@portfolio.com"
              className="flex items-center gap-4 p-4 rounded-xl bg-sre-card border border-sre-border hover:border-sre-green/30 transition-all group"
            >
              <Mail className="w-6 h-6 text-sre-green group-hover:scale-110 transition-transform" />
              <div>
                <div className="font-semibold text-gray-100">Email</div>
                <div className="text-sm text-gray-400">dani@portfolio.com</div>
              </div>
            </a>
            <a
              href="https://github.com/YOUR_USER"
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-4 p-4 rounded-xl bg-sre-card border border-sre-border hover:border-sre-blue/30 transition-all group"
            >
              <Github className="w-6 h-6 text-sre-blue group-hover:scale-110 transition-transform" />
              <div>
                <div className="font-semibold text-gray-100">GitHub</div>
                <div className="text-sm text-gray-400">
                  github.com/YOUR_USER
                </div>
              </div>
            </a>
            <a
              href="https://linkedin.com/in/YOUR_PROFILE"
              target="_blank"
              rel="noopener noreferrer"
              className="flex items-center gap-4 p-4 rounded-xl bg-sre-card border border-sre-border hover:border-sre-purple/30 transition-all group"
            >
              <Linkedin className="w-6 h-6 text-sre-purple group-hover:scale-110 transition-transform" />
              <div>
                <div className="font-semibold text-gray-100">LinkedIn</div>
                <div className="text-sm text-gray-400">
                  linkedin.com/in/YOUR_PROFILE
                </div>
              </div>
            </a>
          </div>

          {submitted ? (
            <div className="flex flex-col items-center justify-center p-8 rounded-xl bg-sre-card border border-sre-green/30 text-center">
              <CheckCircle className="w-16 h-16 text-sre-green mb-4" />
              <h3 className="text-xl font-bold text-gray-100 mb-2">
                Message Sent!
              </h3>
              <p className="text-gray-400">
                Thank you for reaching out. I&apos;ll get back to you soon.
              </p>
            </div>
          ) : (
            <form onSubmit={handleSubmit} className="space-y-4">
              <input
                type="text"
                placeholder="Your Name"
                required
                value={form.name}
                onChange={(e) => setForm({ ...form, name: e.target.value })}
                className="w-full bg-sre-card border border-sre-border rounded-lg px-4 py-3 text-gray-200 placeholder-gray-600 focus:outline-none focus:border-sre-green/50"
              />
              <input
                type="email"
                placeholder="Your Email"
                required
                value={form.email}
                onChange={(e) => setForm({ ...form, email: e.target.value })}
                className="w-full bg-sre-card border border-sre-border rounded-lg px-4 py-3 text-gray-200 placeholder-gray-600 focus:outline-none focus:border-sre-green/50"
              />
              <textarea
                placeholder="Your Message"
                required
                rows={5}
                value={form.message}
                onChange={(e) => setForm({ ...form, message: e.target.value })}
                className="w-full bg-sre-card border border-sre-border rounded-lg px-4 py-3 text-gray-200 placeholder-gray-600 focus:outline-none focus:border-sre-green/50 resize-none"
              />
              <button
                type="submit"
                className="w-full flex items-center justify-center gap-2 px-6 py-3 bg-sre-green/10 border border-sre-green/30 rounded-lg text-sre-green font-semibold hover:bg-sre-green/20 transition-colors"
              >
                <Send className="w-4 h-4" />
                Send Message
              </button>
            </form>
          )}
        </div>
      </div>
    </section>
  );
}
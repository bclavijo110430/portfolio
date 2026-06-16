'use client';

import { useState, useRef, useEffect } from 'react';
import { Send, Bot, User, Loader2 } from 'lucide-react';

interface Message {
  role: 'user' | 'assistant';
  content: string;
  timestamp: Date;
}

const predefinedQuestions = [
  'What is your SRE experience?',
  'Tell me about your Kubernetes projects',
  'What observability tools do you use?',
  'How do you handle incident response?',
  'What automation have you built?',
];

export function Chatbot() {
  const [messages, setMessages] = useState<Message[]>([
    {
      role: 'assistant',
      content:
        "Hello! I'm the AI assistant for this SRE portfolio. I can tell you about my experience, projects, and technical skills. What would you like to know?",
      timestamp: new Date(),
    },
  ]);
  const [input, setInput] = useState('');
  const [isLoading, setIsLoading] = useState(false);
  const messagesEndRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
  }, [messages]);

  const sendMessage = async (content: string) => {
    if (!content.trim() || isLoading) return;

    const userMessage: Message = {
      role: 'user',
      content: content.trim(),
      timestamp: new Date(),
    };

    setMessages((prev) => [...prev, userMessage]);
    setInput('');
    setIsLoading(true);

    try {
      const res = await fetch(
        `${process.env.NEXT_PUBLIC_CHATBOT_URL || 'https://chatbot.YOUR_DOMAIN.com'}/chat`,
        {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ message: content }),
        }
      );

      if (!res.ok) throw new Error('Chat service unavailable');

      const data = await res.json();
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: data.response,
          timestamp: new Date(),
        },
      ]);
    } catch {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content:
            "I'm sorry, the chat service is currently unavailable. Please try again later or use the contact form below.",
          timestamp: new Date(),
        },
      ]);
    } finally {
      setIsLoading(false);
    }
  };

  return (
    <section id="chatbot" className="py-24 px-4 bg-sre-darker/50">
      <div className="max-w-4xl mx-auto">
        <div className="text-center mb-12">
          <span className="font-mono text-sm text-sre-green mb-4 block">
            $ kubectl logs -f deployment/chatbot -n portfolio
          </span>
          <h2 className="text-4xl font-bold text-gray-100 mb-4">
            AI Assistant
          </h2>
          <p className="text-gray-400 max-w-2xl mx-auto text-lg">
            Ask me about my experience, skills, or projects. Powered by a local
            LLM (no data leaves this server).
          </p>
        </div>

        <div className="rounded-xl bg-sre-card border border-sre-border overflow-hidden">
          <div className="p-4 border-b border-sre-border flex items-center gap-2">
            <Bot className="w-5 h-5 text-sre-green" />
            <span className="font-mono text-sm text-sre-green">
              sre-assistant
            </span>
            <span className="ml-auto w-2 h-2 rounded-full bg-sre-green animate-pulse" />
          </div>

          <div className="h-96 overflow-y-auto p-4 space-y-4">
            {messages.map((msg, i) => (
              <div
                key={i}
                className={`flex gap-3 ${
                  msg.role === 'user' ? 'justify-end' : 'justify-start'
                }`}
              >
                {msg.role === 'assistant' && (
                  <div className="w-8 h-8 rounded-full bg-sre-green/10 flex items-center justify-center flex-shrink-0">
                    <Bot className="w-4 h-4 text-sre-green" />
                  </div>
                )}
                <div
                  className={`max-w-[70%] p-3 rounded-xl text-sm leading-relaxed ${
                    msg.role === 'user'
                      ? 'bg-sre-green/10 text-gray-200 border border-sre-green/20'
                      : 'bg-sre-darker text-gray-300 border border-sre-border'
                  }`}
                >
                  {msg.content}
                </div>
                {msg.role === 'user' && (
                  <div className="w-8 h-8 rounded-full bg-sre-blue/10 flex items-center justify-center flex-shrink-0">
                    <User className="w-4 h-4 text-sre-blue" />
                  </div>
                )}
              </div>
            ))}
            {isLoading && (
              <div className="flex gap-3">
                <div className="w-8 h-8 rounded-full bg-sre-green/10 flex items-center justify-center">
                  <Loader2 className="w-4 h-4 text-sre-green animate-spin" />
                </div>
                <div className="bg-sre-darker border border-sre-border p-3 rounded-xl">
                  <span className="text-gray-500 text-sm">Thinking...</span>
                </div>
              </div>
            )}
            <div ref={messagesEndRef} />
          </div>

          <div className="p-3 border-t border-sre-border">
            <div className="flex flex-wrap gap-2 mb-3">
              {predefinedQuestions.map((q) => (
                <button
                  key={q}
                  onClick={() => sendMessage(q)}
                  className="px-3 py-1 text-xs font-mono rounded-full bg-sre-darker border border-sre-border text-gray-400 hover:text-sre-green hover:border-sre-green/30 transition-colors"
                >
                  {q}
                </button>
              ))}
            </div>
            <form
              onSubmit={(e) => {
                e.preventDefault();
                sendMessage(input);
              }}
              className="flex gap-2"
            >
              <input
                type="text"
                value={input}
                onChange={(e) => setInput(e.target.value)}
                placeholder="Ask me about SRE, Kubernetes, observability..."
                className="flex-1 bg-sre-darker border border-sre-border rounded-lg px-4 py-2 text-sm text-gray-200 placeholder-gray-600 focus:outline-none focus:border-sre-green/50"
                disabled={isLoading}
              />
              <button
                type="submit"
                disabled={isLoading || !input.trim()}
                className="px-4 py-2 bg-sre-green/10 border border-sre-green/30 rounded-lg text-sre-green hover:bg-sre-green/20 transition-colors disabled:opacity-50"
              >
                <Send className="w-4 h-4" />
              </button>
            </form>
          </div>
        </div>
      </div>
    </section>
  );
}
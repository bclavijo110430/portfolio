import { Hero } from '@/components/Hero';
import { About } from '@/components/About';
import { Projects } from '@/components/Projects';
import { Observability } from '@/components/Observability';
import { Chatbot } from '@/components/Chatbot';
import { Contact } from '@/components/Contact';
import { Navbar } from '@/components/Navbar';
import { Footer } from '@/components/Footer';

export default function Home() {
  return (
    <>
      <Navbar />
      <main>
        <Hero />
        <About />
        <Projects />
        <Observability />
        <Chatbot />
        <Contact />
      </main>
      <Footer />
    </>
  );
}
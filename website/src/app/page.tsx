"use client";

import { Blog2 } from "@/components/custom/blog-section";
import { Case2 } from "@/components/custom/case-section";
import { CTA1 } from "@/components/custom/contact-section";
import { ContactImrabo } from "@/components/custom/contact-us-section";
import { FAQ2 } from "@/components/custom/faq-section";
import { Feature2 } from "@/components/custom/features-section";
import { Footer1 } from "@/components/custom/footer-section";
import { Hero5 } from "@/components/custom/hero-section";
import { Header1 } from "@/components/custom/navigation-bar";
import { Testimonials1 } from "@/components/custom/tursted-by-section";

export default function Home() {
  return (
    <main className="w-full min-h-screen bg-zinc-950/50 text-white">
      <Hero5 />
      <Case2 />
      {/* Uncomment if needed */}
      {/* <Testimonials1 /> */}
      <Feature2 />
      <FAQ2 />
      <section id="contact">
        <ContactImrabo />
      </section>
      <Footer1 />
    </main>
  );
}

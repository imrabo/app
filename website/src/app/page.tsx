'use client'

import { useEffect, useState } from "react";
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
import { ScrollArea } from "@/components/ui/scroll-area";


export default function Home() {
 

  return (
      <div className="h-screen overflow-hidden bg-zinc-950/50">
    <ScrollArea className="h-screen overflow-hidden ">
    
   
   
 <Hero5 />
 <Case2 />
 {/* <Testimonials1 /> */}
 <Feature2/>
 
 <FAQ2 />
 <section id="contact"><ContactImrabo /></section>
 <Footer1 />
</ScrollArea>
</div>
  );
}

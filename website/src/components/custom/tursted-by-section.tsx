"use client";

import { useEffect, useState } from "react";
import Image from "next/image";
import logo from "@/public/output-onlinegiftools.gif";
import {
  Carousel,
  CarouselApi,
  CarouselContent,
  CarouselItem,
} from "@/components/ui/carousel";
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar";

const testimonials = [
  {
    name: "Alice Carter",
    company: "Google",
    domain: "google.com",
    feedback: "Imrabo transformed our workflow. The AI assistant is incredibly smart and intuitive!",
  },
  {
    name: "Michael Smith",
    company: "Microsoft",
    domain: "microsoft.com",
    feedback: "A game-changer in automation! The seamless integration saved us countless hours.",
  },
  {
    name: "Sophia Johnson",
    company: "Amazon",
    domain: "amazon.com",
    feedback: "Super responsive and insightful. Feels like working with a real human assistant.",
  },
  {
    name: "David Brown",
    company: "Tesla",
    domain: "tesla.com",
    feedback: "The AI capabilities are unmatched. Highly recommend Imrabo for businesses!",
  },
];

export const Testimonials1 = () => {
  const [api, setApi] = useState<CarouselApi>();
  const [current, setCurrent] = useState(0);

  useEffect(() => {
    if (!api) return;
    const interval = setInterval(() => {
      const next = (current + 1) % testimonials.length;
      api.scrollTo(next);
      setCurrent(next);
    }, 5000);
    return () => clearInterval(interval);
  }, [api, current]);

  return (
    <section className="relative w-full py-20 lg:py-32 overflow-hidden">
      <Image
        src={logo}
        fill
        alt="Background Blur"
        className="absolute inset-0 object-cover opacity-40 blur-2xl z-[-1]"
      />

      <div className="container mx-auto px-4">
        <div className="text-center mb-12">
          <h2 className="text-4xl md:text-5xl font-bold text-blue-500 tracking-tight">
            Trusted by Leading Companies
          </h2>
          <p className="text-muted-foreground text-base md:text-lg mt-4 max-w-xl mx-auto">
            See what our customers have to say about Imrabo’s automation magic.
          </p>
        </div>

        <Carousel setApi={setApi} className="w-full max-w-5xl mx-auto">
          <CarouselContent>
            {testimonials.map((testimonial, index) => (
              <CarouselItem key={index} className="md:basis-1/2 px-4">
                <div className=" backdrop-blur-lg border border-white/10 p-8 rounded-2xl shadow-xl transition-transform hover:scale-[1.03] flex flex-col justify-between h-full bg-white/70">
                  {/* Logo */}
                  <Image
                    src={`https://logo.clearbit.com/${testimonial.domain}`}
                    alt={`${testimonial.company} logo`}
                    width={100}
                    height={40}
                    className="mb-4 self-center"
                    onError={(e) =>
                      (e.currentTarget.src = "/fallback-logo.png")
                    }
                  />

                  {/* Feedback */}
                  <p className="text-base text-gray-200 italic mb-6 text-center">
                    “{testimonial.feedback}”
                  </p>

                  {/* Author */}
                  <div className="flex items-center gap-4 mt-auto">
                    <Avatar className="h-12 w-12 border-2 border-blue-400">
                      <AvatarImage
                        src={`https://avatars.dicebear.com/api/adventurer/${testimonial.name}.svg`}
                        alt={testimonial.name}
                      />
                      <AvatarFallback>{testimonial.name[0]}</AvatarFallback>
                    </Avatar>
                    <div>
                      <p className="text-white font-medium">{testimonial.name}</p>
                      <p className="text-sm text-blue-300">{testimonial.company}</p>
                    </div>
                  </div>
                </div>
              </CarouselItem>
            ))}
          </CarouselContent>
        </Carousel>
      </div>
    </section>
  );
};

"use client";

import { useEffect, useState } from "react";
import Image from "next/image";
import {
  Carousel,
  CarouselApi,
  CarouselContent,
  CarouselItem,
} from "@/components/ui/carousel";

const companies = [
  { name: "Google", logo: "https://logo.clearbit.com/google.com" },
  { name: "Microsoft", logo: "https://logo.clearbit.com/microsoft.com" },
  { name: "Amazon", logo: "https://logo.clearbit.com/amazon.com" },
  { name: "Tesla", logo: "https://logo.clearbit.com/tesla.com" },
  { name: "Netflix", logo: "https://logo.clearbit.com/netflix.com" },
  { name: "Facebook", logo: "https://logo.clearbit.com/facebook.com" },
  { name: "Apple", logo: "https://logo.clearbit.com/apple.com" },
  { name: "IBM", logo: "https://logo.clearbit.com/ibm.com" },
  { name: "Adobe", logo: "https://logo.clearbit.com/adobe.com" },
  { name: "Salesforce", logo: "https://logo.clearbit.com/salesforce.com" },
];

export const Case2 = () => {
  const [api, setApi] = useState<CarouselApi | undefined>();
  const [current, setCurrent] = useState(0);

  useEffect(() => {
    if (!api) return;

    const interval = setInterval(() => {
      const next = (current + 1) % companies.length;
      api.scrollTo(next);
      setCurrent(next);
    }, 2500);

    return () => clearInterval(interval);
  }, [api, current]);

  return (
    <section className="w-full py-20 lg:py-32 px-5 bg-white">
      <div className="container mx-auto">
        <div className="flex flex-col lg:flex-row items-center gap-8">
          <h3 className="text-2xl lg:text-3xl font-semibold text-left text-blue-600 tracking-tight w-full lg:max-w-sm">
            Trusted by Market Leaders
          </h3>

          <div className="relative w-full">
            <div className="absolute inset-0 bg-gradient-to-r from-white via-transparent to-white pointer-events-none z-10" />
            <Carousel setApi={setApi} className="w-full">
              <CarouselContent>
                {companies.map((company, index) => (
                  <CarouselItem
                    key={index}
                    className="basis-1/3 sm:basis-1/4 md:basis-1/5 lg:basis-1/6"
                  >
                    <div className="flex items-center justify-center p-4 bg-white rounded-lg shadow-md aspect-square">
                      <Image
                        src={company.logo}
                        alt={company.name}
                        width={80}
                        height={80}
                        className="object-contain"
                      />
                    </div>
                  </CarouselItem>
                ))}
              </CarouselContent>
            </Carousel>
          </div>
        </div>
      </div>
    </section>
  );
};

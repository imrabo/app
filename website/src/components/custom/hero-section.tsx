"use client";

import { useEffect, useMemo, useState } from "react";
import { motion } from "framer-motion";
import { MoveRight, Bot, Sparkles, Cpu, Mic, Bug } from "lucide-react";
import { Button } from "@/components/ui/button";
import Image from "next/image";
import logo from "@/public/output-onlinegiftools.gif"
import Link from "next/link";


export const Hero5 = () => {
  const [titleNumber, setTitleNumber] = useState(0);
  const titles = useMemo(
    () => ["adaptive", "intelligent", "powerful", "human-like", "insightful"],
    []
  );

  useEffect(() => {
    const interval = setInterval(() => {
      setTitleNumber((prev) => (prev + 1) % titles.length);
    }, 2000);
    return () => clearInterval(interval);
  }, [titles.length]);

  return (
    <div>
      <Image
    src={logo}
    fill
    alt="Logo"
    className="object-cover w-full h-full absolute top-0 left-0 z-[-1] blur-3xl"
    
    />
   
    <div className="w-full min-h-screen flex items-center justify-center p-6 ">
     

      
      <div className="container mx-auto flex flex-col items-center text-center gap-6">
        {/* Animated Highlighted Text */}
        <motion.div
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8 }}
        >
          <Button variant='ghost' size="sm" className="gap-2  text-white">
          <Bug className="w-4 h-4" />Bugs & Glitches
          </Button>
        </motion.div>

        {/* Dynamic Changing Title */}
        {/* <motion.h1
          className="text-5xl md:text-7xl font-bold text-white tracking-tighter text-center"
          initial={{ opacity: 0, y: -20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.2 }}
        >
          <span className="text-blue-400 block">Imrabo:</span>
          <span className="relative inline-block mt-2 text-blue-300">
            {titles.map((title, index) => (
              <motion.span
                key={index}
                className="absolute left-0 w-full font-semibold"
                initial={{ opacity: 0, y: 10 }}
                animate={titleNumber === index ? { opacity: 1, y: 0 } : { opacity: 0, y: -10 }}
                transition={{ duration: 0.5 }}
              >
                Your {title} AI Assistant
              </motion.span>
            ))}
          </span>
        </motion.h1> */}

        <div className="flex gap-4 flex-col text-white">
            <h1 className="text-5xl md:text-7xl max-w-2xl tracking-tighter text-center font-regular">
              <span className="text-spektr-cyan-50"><b>Imrabo:</b> AI & IOT</span>
              <span className="relative flex w-full justify-center overflow-hidden text-center md:pb-4 md:pt-1">
                &nbsp;
                {titles.map((title, index) => (
                  <motion.span
                    key={index}
                    className="absolute font-semibold"
                    initial={{ opacity: 0, y: "-100" }}
                    transition={{ type: "spring", stiffness: 50 }}
                    animate={
                      titleNumber === index
                        ? {
                            y: 0,
                            opacity: 1,
                          }
                        : {
                            y: titleNumber > index ? -150 : 150,
                            opacity: 0,
                          }
                    }
                  >
                    {title}
                  </motion.span>
                ))}
              </span>
            </h1>

            <p className="text-lg md:text-xl leading-relaxed tracking-tight max-w-2xl text-center text-white">
            Imrabo isn't just an AI. It's a thinking, evolving assistant that helps you work smarter, automate tasks, and stay ahead.
       
            </p>
          </div>


       
        {/* CTA Buttons */}
        <motion.div
          className="flex flex-col sm:flex-row gap-4 mt-4"
          initial={{ opacity: 0, y: 20 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.8, delay: 0.6 }}
        >
          <Link href="https://app.imrabo.com/log-in" target="_blank">
          <Button size="lg" variant='outline' className="gap-2 bg-transparent text-white hover:text-blue-500 hover:bg-white hover:border-0 hover:gap-5 ease-in-out shadow-2xl">
            Get Started <MoveRight className="w-5 h-5" />
          </Button>
          </Link>
          
        </motion.div>
      </div>
    </div>
    </div>
  );
};

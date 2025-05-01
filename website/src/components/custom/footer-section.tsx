"use client";

import Link from "next/link";
import { useTheme } from "next-themes";
import { useEffect, useState } from "react";
import {
  Facebook,
  Twitter,
  Instagram,
  Linkedin,
  Sun,
  Moon,
} from "lucide-react";

export const Footer1 = () => {
  const { theme, setTheme } = useTheme();
  const [mounted, setMounted] = useState(false);

  useEffect(() => setMounted(true), []);

  const navigationItems = [
    {
      title: "Social",
      items: [
        { title: "AI Insights", href: "/ai-insights" },
        { title: "Automation", href: "/automation" },
        { title: "Security", href: "/security" },
        { title: "Integrations", href: "/integrations" },
      ],
    },
    {
      title: "Platform",
      description: "Powering the future of smart business management.",
      items: [
        { title: "AI Insights", href: "/ai-insights" },
        { title: "Automation", href: "/automation" },
        { title: "Security", href: "/security" },
        { title: "Integrations", href: "/integrations" },
      ],
    },
    {
      title: "Company",
      description: "Get to know the team behind Imrabo.",
      items: [
        { title: "About Us", href: "/about" },
        { title: "Careers", href: "/careers" },
        { title: "Partners", href: "/partners" },
        { title: "Contact", href: "/contact" },
      ],
    },
  ];

  return (
    <footer className="w-full py-20 lg:py-40 bg-black  text-white px-5">
      <div className="container mx-auto">
        <div className="grid lg:grid-cols-2 gap-10 items-start">
          {/* Left Section */}
          <div className="flex flex-col gap-8 items-start">
            <div className="flex flex-col gap-2">
              <h2 className="text-3xl md:text-5xl font-semibold">I'm Rabo</h2>
              <p className="text-lg max-w-lg leading-relaxed text-gray-300">
                Elevating business efficiency with AI-driven solutions.
              </p>
            </div>

            <div className="flex flex-row gap-20">
              <div className="flex flex-col text-sm text-gray-400">
                <p>123 Innovation Street</p>
                <p>San Francisco, CA</p>
                <p>USA</p>
              </div>
              <div className="flex flex-col text-sm text-gray-400 gap-1">
                <Link href="/terms" className="hover:text-gray-200">Terms of Service</Link>
                <Link href="/privacy" className="hover:text-gray-200">Privacy Policy</Link>
              </div>
            </div>

            {/* Social Media Icons */}
            <div className="flex gap-6 mt-4">
              <Link href="https://facebook.com" aria-label="Facebook" target="_blank">
                <Facebook className="w-5 h-5 text-gray-400 hover:text-white transition" />
              </Link>
              <Link href="https://twitter.com" aria-label="Twitter" target="_blank">
                <Twitter className="w-5 h-5 text-gray-400 hover:text-white transition" />
              </Link>
              <Link href="https://linkedin.com" aria-label="LinkedIn" target="_blank">
                <Linkedin className="w-5 h-5 text-gray-400 hover:text-white transition" />
              </Link>
              <Link href="https://instagram.com" aria-label="Instagram" target="_blank">
                <Instagram className="w-5 h-5 text-gray-400 hover:text-white transition" />
              </Link>
            </div>

            {/* Theme Toggle */}
            {mounted && (
              <button
                onClick={() => setTheme(theme === "light" ? "dark" : "light")}
                className="mt-4 flex items-center gap-2 text-gray-300 hover:text-white transition"
              >
                {theme === "light" ? (
                  <>
                    <Moon className="w-5 h-5" />
                    Dark Mode
                  </>
                ) : (
                  <>
                    <Sun className="w-5 h-5" />
                    Light Mode
                  </>
                )}
              </button>
            )}
          </div>

          {/* Right Section - Navigation */}
          <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-10 items-start">
            {navigationItems.map((item) => (
              <div key={item.title} className="flex flex-col gap-2">
                <p className="text-xl font-medium">{item.title}</p>
                {item.items &&
                  item.items.map((subItem) => (
                    <Link
                      key={subItem.title}
                      href={subItem.href}
                      className="text-gray-400 hover:text-white transition"
                    >
                      {subItem.title}
                    </Link>
                  ))}
              </div>
            ))}
          </div>
        </div>
      </div>
    </footer>
  );
};

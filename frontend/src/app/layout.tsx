import type { Metadata } from "next";
import { DM_Sans } from "next/font/google";
import { Toaster } from "@/components/ui/sonner"
import NextTopLoader from "nextjs-toploader"

import "./globals.css";
import Head from "next/head";

const dmSans = DM_Sans({
  variable: "--font-dm-sans",
  subsets: ["latin"],
  weight: ["400", "500", "700"], // Adjust weights as needed
});

export const metadata: Metadata = {
  title: "Imrabo",
  description: "AI & IOT Automation",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="en">
      <Head>
        <link rel="icon" href='/favicon.png' />
      </Head>
      <body className={`${dmSans.variable} antialiased`}>
      <NextTopLoader color="#3b82f6" showSpinner={false} />
        {children}
        <Toaster />
      </body>
    </html>
  );
}

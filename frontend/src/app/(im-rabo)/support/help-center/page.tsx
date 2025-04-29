'use client'

import { useEffect, useState } from "react";
import Link from "next/link";
import { Card, CardContent, CardHeader, CardTitle } from "@/components/ui/card";
import { Button } from "@/components/ui/button";

export default function HelpCenter() {
  const [isClient, setIsClient] = useState(false);

  useEffect(() => {
    setIsClient(true); // Will be true when running on the client
  }, []);

  return (
    <div className="container mx-auto p-6 space-y-6">
      {/* Help Center */}
      <Card className="shadow-md hover:shadow-xl transition-all duration-300">
        <CardHeader>
          <CardTitle className="text-lg font-semibold">Help Center</CardTitle>
        </CardHeader>
        <CardContent>
          <p className="text-gray-600 dark:text-gray-300">
            Find answers to your questions or get in touch with us.
          </p>
          <div className="flex gap-4 mt-6 flex-col sm:flex-row">
            <Link href="/dashboard/support/FAQs">
              <Button
                variant="outline"
                className="w-full sm:w-auto"
                aria-label="Go to FAQs"
              >
                FAQs
              </Button>
            </Link>
            <Link href="/dashboard/support/contact">
              <Button
                className="w-full sm:w-auto mt-4 sm:mt-0"
                aria-label="Contact Support"
              >
                Contact Support
              </Button>
            </Link>
          </div>
        </CardContent>
      </Card>

      {/* Example of using sessionStorage only on the client */}
      {isClient && (
        <button
          onClick={() => {
            // Now you can safely use sessionStorage
            sessionStorage.setItem("visited", "true");
            console.log("Session storage updated.");
          }}
        >
          Set Session Storage
        </button>
      )}
    </div>
  );
}

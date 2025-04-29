"use client";

import { useEffect, useState } from "react";
import { Progress } from "@/components/ui/progress";

export default function LoadingScreen() {
  const [progress, setProgress] = useState(0);

  useEffect(() => {
    let interval: NodeJS.Timeout;

    const startProgress = () => {
      interval = setInterval(() => {
        setProgress((prev) => {
          if (prev >= 100) {
            clearInterval(interval);
            setTimeout(() => {
              setProgress(0);
              startProgress(); // Restart after 1 second
            }, 1000);
            return 100;
          }
          return prev + 5;
        });
      }, 40);
    };

    startProgress();

    return () => clearInterval(interval);
  }, []);

  return (
    <div className="flex flex-col items-center justify-center min-h-screen p-4">
      <div className="flex flex-col items-center gap-6">
      

        {/* Progress Bar */}
        <Progress
          value={progress}
          className="h-1 w-64 rounded-full bg-blue-100"
     
        />

        {/* Loading Text */}
        <p className="text-sm text-black font-normal tracking-wide mt-2 animate-pulse">
          Loading... {progress}%
        </p>
      </div>
    </div>
  );
}

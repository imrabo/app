"use client";

import { useEffect, useState } from "react";
import { useRouter } from "next/navigation";
import { toast } from "sonner";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Label } from "@/components/ui/label";

export default function ForgotPassword() {
  const [email, setEmail] = useState("");
  const [loading, setLoading] = useState(false);
  const router = useRouter();

  useEffect(() => {
    const token = sessionStorage.getItem("token");
    if (token) {
      router.push("/dashboard");
    }
  }, [router]);

  const handleForgotPassword = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!email) {
      toast.error("Please enter your email.");
      return;
    }

    setLoading(true);
    try {
      const response = await fetch(`https://imrabo.onrender.com/auth/forgot-password`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ email }),
      });

      const data = await response.json();

      if (response.ok) {
        toast.success("Password reset OTP sent to your email!");
        sessionStorage.setItem("email", email);
        router.push("/reset-verification");
      } else {
        toast.error(data.msg || "Request failed.");
      }
    } catch (error) {
      toast.error("Something went wrong.");
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="flex min-h-screen w-full items-center justify-center p-6 md:p-10">
      <div className="w-full max-w-sm">
        <div className="flex flex-col gap-6">
          <form onSubmit={handleForgotPassword}>
            <div className="flex flex-col gap-6">
              <div className="flex flex-col items-center gap-2">
                <h1 className="text-xl font-bold">Forgot your password?</h1>
                <p className="text-sm text-muted-foreground text-center">
                  Enter your registered email and we’ll send you an OTP to reset your password.
                </p>
              </div>

              <div className="flex flex-col gap-6">
                <div className="grid gap-2">
                  <Label htmlFor="email">Email</Label>
                  <Input
                    id="email"
                    type="email"
                    placeholder="you@example.com"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    required
                  />
                </div>
                <Button type="submit" className="w-full" disabled={loading}>
                  {loading ? "Sending OTP..." : "Send Reset OTP"}
                </Button>
              </div>
            </div>
          </form>

          <div className="text-center text-sm">
            Remembered your password?{" "}
            <a href="/log-in" className="underline underline-offset-4">
              Login
            </a>
          </div>
        </div>
      </div>

      {/* Fixed Bottom Footer */}
      <div className="fixed bottom-0 left-0 w-full bg-white shadow-md p-4">
        <div className="text-center text-xs text-muted-foreground">
          <p>
            By continuing, you agree to our{" "}
            <br />
            <Button variant="link" size="sm" className="text-xs text-black dark:text-white">
              Terms of Service
            </Button>{" "}
            and{" "}
            <Button variant="link" size="sm" className="text-xs text-black dark:text-white">
              Privacy Policy
            </Button>
          </p>
        </div>
      </div>
    </div>
  );
}

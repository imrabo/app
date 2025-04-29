'use client'

import { useState, useEffect } from "react";
import { Avatar } from "@/components/ui/avatar";
import { Button } from "@/components/ui/button";
import { Card, CardContent } from "@/components/ui/card";
import { Switch } from "@/components/ui/switch";
import { useTheme } from "next-themes";
import { Sun, Moon, Settings, Headphones, User2 } from "lucide-react";
import QRCode from "qrcode";

export default function ProfilePage() {
  const { theme, setTheme } = useTheme();
  const [darkMode, setDarkMode] = useState(theme === "dark");
  const [notifications, setNotifications] = useState(true);
  const [twoFactorAuth, setTwoFactorAuth] = useState(false);
  const [token, setToken] = useState<string | null>(null);
  const [showToken, setShowToken] = useState(false);
  const [qrCodeUrl, setQrCodeUrl] = useState<string | null>(null);

  useEffect(() => {
    const savedToken = sessionStorage.getItem('token');
    setToken(savedToken);

    if (savedToken) {
      QRCode.toDataURL(savedToken)
        .then(url => {
          setQrCodeUrl(url);
        })
        .catch(err => {
          console.error("Failed to generate QR Code", err);
        });
    }
  }, []);

  const handleShowToken = () => {
    setShowToken(!showToken);
  };

  return (
    <div className="container mx-auto p-6 flex flex-col items-center text-center text-black dark:text-white space-y-5">
      {/* Avatar and User Info */}
      <div className="flex justify-center items-center space-x-3">
        <Avatar className="w-32 h-32 mb-4 border-2 border-zinc-500 flex justify-center items-center">
          <User2 className="text-black dark:text-white h-10 w-10" />
        </Avatar>
        <div className="text-start">
          <h2 className="text-2xl font-semibold">John Doe</h2>
          <p className="text-gray-500 dark:text-gray-400">john.doe@example.com</p>
          <p className="text-gray-500 dark:text-gray-400">IP: address</p>
        </div>
      </div>

      

     

    

      {/* Token & QR Code Section */}
      <div className="mt-6 w-full flex flex-col items-center space-y-4">
        <Button onClick={handleShowToken} className="w-fit">
          {showToken ? "Hide Token & QR" : "Show Token & QR"}
        </Button>

        {showToken && (
          <>
            {token ? (
              <Card className="max-w-md w-full border rounded-lg shadow-md p-4">
                <CardContent className="flex flex-col items-center space-y-4 p-0">
                  <h4 className="text-md font-semibold">Your Token</h4>
                  <div className="break-words bg-gray-100 dark:bg-gray-800 p-3 rounded text-xs w-full">
                    {token}
                  </div>

                  {qrCodeUrl && (
                    <div className="flex justify-center">
                      <img src={qrCodeUrl} alt="Token QR Code" className="w-40 h-40" />
                    </div>
                  )}
                </CardContent>
              </Card>
            ) : (
              <p className="text-red-500">No token found in sessionStorage.</p>
            )}
          </>
        )}
      </div>
    </div>
  );
}

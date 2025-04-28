"use client";

import { useEffect, useState } from "react";
import { useParams } from "next/navigation";
import dynamic from "next/dynamic";

import { Button } from "@/components/ui/button";
import { Card, CardHeader, CardFooter, CardContent } from "@/components/ui/card";
import { Dialog, DialogContent, DialogTrigger, DialogHeader, DialogTitle, DialogFooter } from "@/components/ui/dialog"; // Ensure Dialog from shadcn/ui is used

import { Avatar } from "@radix-ui/react-avatar";
import { CircuitBoard, Pencil, Trash, CheckCircle, XCircle, Link2, QrCode, LineChart } from "lucide-react";

import { LineChart as ReLineChart, Line, XAxis, YAxis, Tooltip, CartesianGrid, ResponsiveContainer } from "recharts";
import QRCode from 'qrcode';
import Link from "next/link";
import LoadingScreen from "@/components/custom/loading/custome-loading";

export default function DeviceDetails() {
  const [isClient, setIsClient] = useState(false);
  const [device, setDevice] = useState<any>(null);
  const [readings, setReadings] = useState<any[]>([]);
  const [qrCodeUrl, setQrCodeUrl] = useState<string | null>(null);
  const { deviceid } = useParams();
  const [loading, setLoading] = useState(false);
  const [showQRModal, setShowQRModal] = useState(false);
  const [activeTab, setActiveTab] = useState<string>("");

  useEffect(() => {
    setIsClient(true);
  }, []);

  useEffect(() => {
    if (deviceid && isClient) {
      fetchDeviceDetails();
    }
  }, [deviceid, isClient]);

  const fetchDeviceDetails = async () => {
    setLoading(true);
    try {
      const response = await fetch(`https://imrabo.onrender.com/device/${deviceid}`, {
        headers: {
          Authorization: `Bearer ${sessionStorage.getItem("token")}`,
        },
      });

      if (response.ok) {
        const data = await response.json();
        if (data?.device) {
          setDevice(data.device);
          const filteredReadings = (data.device.reading || []).filter((item: any) => item !== null && item !== undefined).reverse();
          setReadings(filteredReadings);

          // Generate QR Code URL
          if (data.device.apiURL) {
            const qrUrl = await QRCode.toDataURL(data.device.apiURL);
            setQrCodeUrl(qrUrl);
          }

          // Set active tab to the first field
          const valueKeys = Object.keys(data.device.reading[0]?.data || {});
          setActiveTab(valueKeys[0]);
        } else {
          console.error("Device data missing or malformed", data);
        }
      } else {
        console.error("Failed to fetch device details");
      }
    } catch (error) {
      console.error("Error fetching device details:", error);
    } finally {
      setLoading(false);
    }
  };

  const valueKeys = Object.keys(readings[0]?.data || {});

  const handleDownloadQR = () => {
    if (!qrCodeUrl) return;
    const link = document.createElement('a');
    link.href = qrCodeUrl;
    link.download = `${device?.deviceName || 'qr-code'}.png`;
    link.click();
  };

  if (!isClient || loading || !device) return <LoadingScreen/>;

  return (
    <div className="space-y-4 p-5 pb-10">
      {/* Device Card */}
      <Card className="bg-zinc-50 rounded-lg shadow-lg border-0 border-zinc-200 dark:border-zinc-500 dark:bg-zinc-900">
        <CardHeader className="flex justify-between items-center">
          <div className="flex items-center">
            <Avatar className="bg-zinc-100 dark:bg-zinc-800 h-12 w-12 rounded-full">
              <CircuitBoard className="w-5 h-5 text-blue-500" />
            </Avatar>
            <div className="pl-3.5">
              <h2 className="text-lg font-semibold text-gray-900 dark:text-white">{device.deviceName}</h2>
              <p className="text-xs text-gray-500 dark:text-gray-400">{device.deviceType?.toUpperCase() || "Unknown"}</p>
            </div>
          </div>
          <div className="flex gap-2">
            <Button size="icon" variant="ghost"><Pencil className="text-blue-500" /></Button>
            <Button size="icon" variant="ghost"><Trash className="text-blue-500" /></Button>
            <Button size="icon" variant="ghost" onClick={() => setShowQRModal(true)}><QrCode className="text-blue-500" /></Button>
          </div>
        </CardHeader>

        {/* Device Status and Details */}
        <CardContent className="space-y-2">
          <div className="flex items-center gap-2">
            {device.isActive ? (
              <CheckCircle className="w-4 h-4 text-green-500" />
            ) : (
              <XCircle className="w-4 h-4 text-red-500" />
            )}
            <p className="text-sm text-gray-500 dark:text-gray-400">
              Active: {device.isActive ? "Yes" : "No"}
            </p>
          </div>
          <div className="flex items-center gap-2">
            <Link2 className="w-4 h-4 text-blue-500" />
            <p className="text-sm text-gray-500 dark:text-gray-400">
              Trusted: {device.isTrusted ? "Yes" : "No"}
            </p>
          </div>
          <p className="text-sm text-gray-700 dark:text-gray-500">Last Used: {device.lastUsed ?? "N/A"}</p>
        </CardContent>
      </Card>

      {/* Tabs for Data Fields */}
      <div className="flex gap-4 mt-6">
        {valueKeys.map((valueKey) => (
          <Button
            key={valueKey}
            onClick={() => setActiveTab(valueKey)}
            variant={activeTab === valueKey ? "default" : "outline"}
            className="capitalize"
          >
            {valueKey}
          </Button>
        ))}
      </div>

      {/* Display Chart for Active Tab */}
      <div className="p-4 w-full h-fit mt-4">
        {activeTab && (
          <div>
            <h3 className="text-lg font-semibold">{activeTab}</h3>
            <ResponsiveContainer width="100%" height={300}>
              <ReLineChart data={readings.map((item) => ({
                timestamp: item.timestamp,
                value: item.data[activeTab],
              }))}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="timestamp" />
                <YAxis />
                <Tooltip />
                <Line type="monotone" dataKey="value" stroke="#3b82f6" strokeWidth={2} dot={true} />
              </ReLineChart>
            </ResponsiveContainer>
          </div>
        )}
      </div>

      {/* Terminal-style Logs */}
      <div className="bg-black text-blue-500 font-mono p-4 rounded-2xl max-h-96 overflow-y-auto shadow mt-6">
        <pre className="space-y-1">
          {readings.map((item, index) => (
            <div key={index}>
              <span className="text-green-400">{item.timestamp ?? "Unknown Time"}</span>
              <span>{item.data ? JSON.stringify(item.data) : "No Data"}</span>
            </div>
          ))}
        </pre>
      </div>

      {/* QR Code Modal */}
      <Dialog open={showQRModal} onOpenChange={setShowQRModal}>
        <DialogContent className="sm:max-w-md">
          <DialogHeader>
            <DialogTitle>Device QR Code</DialogTitle>
          </DialogHeader>
          <div className="flex flex-col items-center gap-4">
            {qrCodeUrl && (
              <img src={qrCodeUrl} alt="Device QR Code" className="w-48 h-48" />
            )}
          </div>
          <DialogFooter className="sm:justify-center">
            <Button onClick={handleDownloadQR}>Download QR</Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>

      {/* Footer */}
      <footer className="w-full dark:bg-black py-6 text-center">
        <span className="text-sm dark:text-white">
          &copy; {new Date().getFullYear()} Created By
          <Link href="https://www.linkedin.com/in/iamprathameshmore/" target="_blank">
            <span className="hover:underline text-blue-500 ml-2">@iamprathameshmore</span>
          </Link>
        </span>
      </footer>
    </div>
  );
}

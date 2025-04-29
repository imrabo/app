"use client";

import { useEffect, useState } from "react";
import { useRouter, usePathname } from "next/navigation";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { AppSidebar } from "@/components/custom/dashboard/side-bar";
import {
  SidebarContent,
  SidebarFooter,
  SidebarInset,
  SidebarProvider,
  SidebarTrigger,
} from "@/components/ui/sidebar";
import {
  SunIcon,
  MoonIcon,
  UserCircleIcon,
  LogOutIcon,
  Settings,
  Building,
  BellIcon,
  Search,
} from "lucide-react";
import {
  Breadcrumb,
  BreadcrumbItem,
  BreadcrumbList,
} from "@/components/ui/breadcrumb";
import { ScrollArea } from "@/components/ui/scroll-area";
import LoadingScreen from "@/components/custom/loading/custome-loading";
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuGroup,
  DropdownMenuItem,
  DropdownMenuTrigger,
  DropdownMenuSeparator,
} from "@/components/ui/dropdown-menu";
import ROUTES from "@/constants/route-constants";
import { Separator } from "@/components/ui/separator";
import { Avatar, AvatarImage, AvatarFallback } from "@/components/ui/avatar";
import { Command, CommandDialog, CommandEmpty, CommandGroup, CommandInput, CommandItem, CommandList, CommandSeparator } from "@/components/ui/command";

export default function DashboardLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  const router = useRouter();
  const pathname = usePathname();
  const [isDarkMode, setIsDarkMode] = useState<boolean | null>(null);
  const [loading, setLoading] = useState(true);
  const [token, setToken] = useState<string | null>(null);
  const [openCommand, setOpenCommand] = useState(false);


  useEffect(() => {
    if (typeof window !== "undefined") {
      const storedToken = sessionStorage.getItem("token");
      setToken(storedToken);

      const savedTheme = localStorage.getItem("theme");
      if (savedTheme === "dark") {
        document.documentElement.classList.add("dark");
        setIsDarkMode(true);
      } else {
        document.documentElement.classList.remove("dark");
        setIsDarkMode(false);
      }

      setLoading(false);
    }
  }, []);

  const toggleTheme = () => {
    if (isDarkMode === null) return;
    const newTheme = isDarkMode ? "light" : "dark";
    setIsDarkMode(!isDarkMode);
    document.documentElement.classList.toggle("dark", newTheme === "dark");
    localStorage.setItem("theme", newTheme);
  };

  const handleLogout = () => {
    if (typeof window !== "undefined") {
      sessionStorage.removeItem("token");
    }
    router.replace("/");
  };

  if (loading) return <LoadingScreen />;

  const pathSegments = pathname.split("/").filter(Boolean);

  return (
    <SidebarProvider className="h-screen rounded overflow-hidden">
      <AppSidebar />
      <SidebarInset className="rounded border-white dark:border-black">
        <header className="flex h-16  shrink-0 items-center justify-between px-4 border-b  border-gray-300 dark:border-gray-700">
          {/* Left Section: Breadcrumbs */}
          <div className="flex items-center gap-2">
            <SidebarTrigger className="dark:text-white" />
            <Breadcrumb className="hidden md:block mt-0.5">
              <BreadcrumbList>
                {pathSegments.map((segment, index) => {
                  const href = `/${pathSegments.slice(0, index + 1).join("/")}`;
                  const isLast = index === pathSegments.length - 1;
                  const formattedSegment = segment
                    .replace(/-/g, " ")
                    .replace(/\b\w/g, (char) => char.toUpperCase());

                  return (
                    <BreadcrumbItem key={href}>
                      {isLast ? (
                        <Button size="sm" variant="link" className="text-black dark:text-white">
                          {formattedSegment}
                        </Button>
                      ) : (
                        <>
                          <Link href={href}>
                            <Button size="sm" variant="link" className="text-zinc-700 dark:text-zinc-400">
                              {formattedSegment}
                            </Button>
                          </Link>
                          <span className="mx-2">/</span>
                        </>
                      )}
                    </BreadcrumbItem>
                  );
                })}
              </BreadcrumbList>
            </Breadcrumb>
          </div>

          {/* Right Section: Actions */}
          <div className="flex items-center gap-3">
            {/* <Button variant="ghost" size="icon">
              <Search className="h-6 w-6 text-gray-600 dark:text-white" />
            </Button> */}
            <Button variant="ghost" size="icon" onClick={() => setOpenCommand(true)}>
              <Search className="h-6 w-6 text-gray-600 dark:text-white" />
            </Button>

            <Link href={ROUTES.PROFILE_ORG}>
              <Button variant="ghost">
                <Building className="h-5 w-5" />
              </Button>
            </Link>

            <div className="h-5 w-1">
              <Separator orientation="vertical" />
            </div>

            {/* <Button variant="ghost" size="icon" onClick={toggleTheme}>
              {isDarkMode ? (
                <SunIcon className="h-5 w-5 text-blue-500" />
              ) : (
                <MoonIcon className="h-5 w-5 text-blue-500" />
              )}
            </Button> */}

            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <Button variant="ghost" size="icon" className="relative">
                  <BellIcon className="h-6 w-6 text-gray-600 dark:text-white" />
                  <div className="absolute top-0 right-0 w-3 h-3 bg-red-500 rounded-full" />
                </Button>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-72">
                <DropdownMenuGroup>
                  <DropdownMenuItem className="text-sm">🔔 New message from Admin</DropdownMenuItem>
                  <DropdownMenuItem className="text-sm">✅ Task completed successfully</DropdownMenuItem>
                  <DropdownMenuItem className="text-sm">📢 System update available</DropdownMenuItem>
                </DropdownMenuGroup>
                <DropdownMenuSeparator />
                <DropdownMenuItem className="text-blue-500 hover:underline text-center justify-center">
                  View All Notifications
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>

            <DropdownMenu>
              <DropdownMenuTrigger asChild className="h-6 w-6">
                <Avatar>
                  <AvatarImage
                    src="https://github.com/shadcn.png"
                    alt="User Avatar"

                  />
                  <AvatarFallback>CN</AvatarFallback>
                </Avatar>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="w-48 my-2">
                <DropdownMenuGroup>
                  <Link href={ROUTES.PROFILE}>
                    <DropdownMenuItem>
                      <UserCircleIcon className="mr-2 h-4 w-4" />
                      Profile
                    </DropdownMenuItem>
                  </Link>
                  <Link href={ROUTES.SETTING}>
                    <DropdownMenuItem>
                      <Settings className="mr-2 h-4 w-4" />
                      Settings
                    </DropdownMenuItem>
                  </Link>
                </DropdownMenuGroup>
                <DropdownMenuSeparator />
                <DropdownMenuItem onClick={handleLogout} className="text-red-500">
                  <LogOutIcon className="mr-2 h-4 w-4" />
                  Logout
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </header>

        <ScrollArea className="h-full">
          <main className="p-5">{children}</main>
        </ScrollArea>
      </SidebarInset>
      <CommandDialog open={openCommand} onOpenChange={setOpenCommand}>
        <CommandInput placeholder="Type a command or search..." />
        <CommandList>
          <CommandEmpty>No results found.</CommandEmpty>
          <CommandGroup heading="Suggestions">
            <CommandItem onSelect={() => router.push("/calendar")}>Calendar</CommandItem>
            <CommandItem onSelect={() => router.push("/emoji")}>Search Emoji</CommandItem>
            <CommandItem onSelect={() => router.push("/calculator")}>Calculator</CommandItem>
          </CommandGroup>
          <CommandSeparator />
          <CommandGroup heading="Settings">
            <CommandItem onSelect={() => router.push(ROUTES.PROFILE)}>Profile</CommandItem>
            <CommandItem onSelect={() => router.push("/billing")}>Billing</CommandItem>
            <CommandItem onSelect={() => router.push(ROUTES.SETTING)}>Settings</CommandItem>
          </CommandGroup>
        </CommandList>
      </CommandDialog>


    </SidebarProvider>
  );
}

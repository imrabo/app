"use client"

import * as React from "react"
import Link from "next/link"
import Image from "next/image"
import {
    AudioWaveform,
    BookDashed,
    Bot,
    Command,
    Gamepad,
    HelpCircle,
    LifeBuoy,
    LucideTrainTrack,
    MoonIcon,
    PhoneCall,
    ReceiptText,
    Settings2,
    SquareTerminal,
    Users2,
    SunIcon,
} from "lucide-react"

import {
    Sidebar,
    SidebarContent,
    SidebarFooter,
    SidebarGroup,
    SidebarHeader,
    SidebarMenu,
    SidebarMenuButton,
    SidebarMenuItem,
} from "@/components/ui/sidebar"

import ROUTES from "@/constants/route-constants"
import logo from "@/public/imrabo/logo.png"
import { NavMain } from "./nav-main"

const data = {
    Overview: [{ title: "Dashboard", url: ROUTES.HOME, icon: SquareTerminal }],
    navMain: [
        { title: "Automation", url: ROUTES.AUTOMATION, icon: Bot },
        { title: "Devices", url: ROUTES.DEVICES, icon: Gamepad },
        { title: "Integration", url: ROUTES.INTERGRATION, icon: Settings2 },
        { title: "Teams", url: ROUTES.TEAMS, icon: Users2 },
    ],
    support: [
        { title: "Help Center", url: ROUTES.HELP_CENTER, icon: LifeBuoy },
        { title: "Documentation", url: ROUTES.HELP_CENTER, icon: BookDashed },
        { title: "Contact", url: ROUTES.CONTACT, icon: PhoneCall },
        { title: "Sitemap", url: ROUTES.CONTACT, icon: LucideTrainTrack },
        { title: "FAQs", url: ROUTES.FAQs, icon: HelpCircle },
    ],
}

export function AppSidebar(props: React.ComponentProps<typeof Sidebar>) {
    const [isDarkMode, setIsDarkMode] = React.useState<boolean | null>(null)

    React.useEffect(() => {
        if (typeof window !== "undefined") {
            const savedTheme = localStorage.getItem("theme")
            if (savedTheme === "dark") {
                document.documentElement.classList.add("dark")
                setIsDarkMode(true)
            } else {
                document.documentElement.classList.remove("dark")
                setIsDarkMode(false)
            }
        }
    }, [])

    const toggleTheme = () => {
        if (isDarkMode === null) return
        const newTheme = !isDarkMode ? "dark" : "light"
        setIsDarkMode(!isDarkMode)
        document.documentElement.classList.toggle("dark", newTheme === "dark")
        localStorage.setItem("theme", newTheme)
    }

    return (
        <Sidebar collapsible="icon" {...props} variant="inset" className="h-screen overflow-hidden">
            <SidebarHeader className="m-0 p-0">
                <SidebarGroup>
                    <SidebarMenu>
                        <SidebarMenuItem>
                            <SidebarMenuButton asChild>
                                <Link href={ROUTES.HOME} className="flex items-center gap-2 h-12 justify-start">
                                    <Image src={logo} height={40} width={40} alt="Logo" className="border rounded-full" />
                                    <div>
                                        <span className="text-lg font-semibold">I'm Rabo</span>
                                        <div className="font-mono animate-pulse text-blue-500 text-[8px]">by Bugs & Glitches</div>
                                    </div>
                                </Link>
                            </SidebarMenuButton>
                        </SidebarMenuItem>
                    </SidebarMenu>
                </SidebarGroup>
            </SidebarHeader>

            <SidebarContent>
                <NavMain items={data.Overview} title="Overview" />
                <NavMain items={data.navMain} title="Menus" />
                <NavMain items={data.support} title="Help & Support" />
            </SidebarContent>

            <SidebarFooter className="p-0">
                <SidebarGroup className="py-2 px-3">
                    <SidebarMenu>
                        <SidebarMenuItem>
                            <SidebarMenuButton asChild>
                                <div className="flex items-center justify-between w-full gap-3 p-2 rounded-md hover:bg-muted transition">
                                    <ReceiptText className="w-5 h-5 text-muted-foreground" />
                                    <span className="flex-1 text-sm font-medium">Billing (Free)</span>
                                </div>
                            </SidebarMenuButton>
                        </SidebarMenuItem>
                        <SidebarMenuItem >
                            <SidebarMenuButton asChild  onClick={toggleTheme}>
                                <div
                                    className="w-full flex items-center gap-2 p-2 text-sm rounded-md hover:bg-muted transition"
                                   
                                >
                                    {isDarkMode ? (
                                        <SunIcon className="w-4 h-4 text-blue-500" />
                                    ) : (
                                        <MoonIcon className="w-4 h-4  text-blue-500" />
                                    )}
                                    <span className="text-muted-foreground">{isDarkMode ? "Light" : "Dark"}</span>
                                </div>
                            </SidebarMenuButton>





                        </SidebarMenuItem>
                    </SidebarMenu>
                </SidebarGroup>
            </SidebarFooter>
        </Sidebar>
    )
}

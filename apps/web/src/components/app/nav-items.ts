import { CreditCard, Compass, FolderKanban, Gem, HelpCircle, Home, LayoutTemplate, Settings, type LucideIcon } from "lucide-react";

export type NavItem = { href: string; label: string; short?: string; icon: LucideIcon };

export const primaryNav: NavItem[] = [
  { href: "/dashboard", label: "Ana sayfa", icon: Home },
  { href: "/projects", label: "Uygulamalarım", short: "Uygulamalar", icon: FolderKanban },
  { href: "/templates", label: "Şablonlar", icon: LayoutTemplate },
  { href: "/explore", label: "Keşfet", icon: Compass },
];

export const accountNav: NavItem[] = [
  { href: "/credits", label: "Krediler", icon: Gem },
  { href: "/subscription", label: "Abonelik", icon: CreditCard },
  { href: "/settings", label: "Ayarlar", icon: Settings },
  { href: "/help", label: "Yardım", icon: HelpCircle },
];

export const mobileTabs: NavItem[] = [primaryNav[0], primaryNav[1], primaryNav[2], accountNav[0], accountNav[2]];

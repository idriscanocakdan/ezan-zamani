import {
  CreditCard,
  Compass,
  FolderKanban,
  Gem,
  HelpCircle,
  Home,
  LayoutTemplate,
  Settings,
  Sparkles,
  type LucideIcon,
} from "lucide-react";

export type NavItem = { href: string; label: string; icon: LucideIcon };

export const primaryNav: NavItem[] = [
  { href: "/dashboard", label: "Home", icon: Home },
  { href: "/create", label: "Create App", icon: Sparkles },
  { href: "/projects", label: "My Projects", icon: FolderKanban },
  { href: "/templates", label: "Templates", icon: LayoutTemplate },
  { href: "/explore", label: "Explore", icon: Compass },
];

export const accountNav: NavItem[] = [
  { href: "/credits", label: "Credits", icon: Gem },
  { href: "/subscription", label: "Subscription", icon: CreditCard },
  { href: "/settings", label: "Settings", icon: Settings },
  { href: "/help", label: "Help Center", icon: HelpCircle },
];

export const mobileTabs: NavItem[] = [primaryNav[0], primaryNav[2], primaryNav[1], primaryNav[3], accountNav[2]];

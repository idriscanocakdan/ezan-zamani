"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { cn } from "@/lib/utils";
import { mobileTabs, type NavItem } from "./nav-items";

export function isActive(pathname: string, href: string) {
  return pathname === href || pathname.startsWith(href + "/");
}

export function NavLink({ item, onNavigate }: { item: NavItem; onNavigate?: () => void }) {
  const pathname = usePathname();
  const active = isActive(pathname, item.href);
  const Icon = item.icon;
  return (
    <Link
      href={item.href}
      onClick={onNavigate}
      aria-current={active ? "page" : undefined}
      className={cn(
        "group flex items-center gap-3 rounded-xl px-3 py-2 text-sm font-medium transition-colors",
        active ? "bg-bg-elevated text-fg shadow-card" : "text-fg-muted hover:bg-bg-elevated/60 hover:text-fg",
      )}
    >
      <Icon className={cn("h-4 w-4 shrink-0", active ? "text-accent" : "text-fg-subtle group-hover:text-fg-muted")} />
      {item.label}
    </Link>
  );
}

export function MobileTabBar() {
  const pathname = usePathname();
  const items = mobileTabs;
  return (
    <nav
      aria-label="Primary"
      className="fixed inset-x-0 bottom-0 z-40 grid grid-cols-5 border-t border-border bg-bg-elevated/90 pb-[env(safe-area-inset-bottom)] backdrop-blur-xl lg:hidden"
    >
      {items.map((item) => {
        const active = isActive(pathname, item.href);
        const Icon = item.icon;
        const isCreate = item.href === "/create";
        return (
          <Link
            key={item.href}
            href={item.href}
            aria-current={active ? "page" : undefined}
            className={cn("flex flex-col items-center gap-1 py-2 text-[11px] font-medium", active ? "text-accent" : "text-fg-subtle")}
          >
            {isCreate ? (
              <span className="nova-gradient -mt-5 flex h-11 w-11 items-center justify-center rounded-2xl text-white shadow-card">
                <Icon className="h-5 w-5" />
              </span>
            ) : (
              <Icon className="h-5 w-5" />
            )}
            {isCreate ? "Create" : item.label.replace("My ", "")}
          </Link>
        );
      })}
    </nav>
  );
}

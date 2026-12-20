"use client";

import Link from "next/link";
import { Gem } from "lucide-react";
import { Logo } from "@/components/logo";
import { buttonClasses } from "@/components/ui/button";
import { formatNumber } from "@/lib/utils";
import { NavLink } from "./nav-link";
import { accountNav, primaryNav } from "./nav-items";
import { UserMenu } from "./user-menu";

export type ShellUser = { name: string; email: string; avatarUrl: string | null; credits: number; planName: string };

export function SidebarContent({ user, onNavigate }: { user: ShellUser; onNavigate?: () => void }) {
  return (
    <div className="flex h-full flex-col gap-6 p-4">
      <Link href="/dashboard" onClick={onNavigate} className="px-2 pt-1" aria-label="NOVA AI ana sayfa">
        <Logo />
      </Link>

      <Link href="/dashboard" onClick={onNavigate} className={buttonClasses("primary", "md", "w-full")}>
        + Yeni uygulama
      </Link>

      <nav aria-label="Ana menü" className="space-y-1">
        {primaryNav.map((item) => (
          <NavLink key={item.href} item={item} onNavigate={onNavigate} />
        ))}
      </nav>

      <div className="space-y-1">
        <p className="px-3 pb-1 text-[11px] font-semibold uppercase tracking-wider text-fg-subtle">Hesap</p>
        {accountNav.map((item) => (
          <NavLink key={item.href} item={item} onNavigate={onNavigate} />
        ))}
      </div>

      <div className="mt-auto space-y-3">
        <Link
          href="/credits"
          onClick={onNavigate}
          className="block rounded-2xl border border-border bg-bg-elevated p-3.5 transition-colors hover:border-border-strong"
        >
          <div className="flex items-center justify-between text-xs text-fg-muted">
            <span>{user.planName} plan</span>
            <Gem className="h-3.5 w-3.5 text-accent" />
          </div>
          <p className="mt-1 font-display text-xl font-semibold" data-testid="sidebar-credits">
            {formatNumber(user.credits)} <span className="text-sm font-normal text-fg-muted">kredi</span>
          </p>
        </Link>
        <UserMenu user={user} />
      </div>
    </div>
  );
}

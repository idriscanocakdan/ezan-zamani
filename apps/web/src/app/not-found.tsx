import Link from "next/link";
import { buttonClasses } from "@/components/ui/button";

export default function NotFound() {
  return (
    <div className="flex min-h-[60dvh] flex-col items-center justify-center gap-4 px-6 text-center">
      <p className="font-display text-6xl font-semibold nova-gradient-text">404</p>
      <p className="text-fg-muted">This page doesn&apos;t exist, or you don&apos;t have access to it.</p>
      <Link href="/dashboard" className={buttonClasses("primary")}>Go to dashboard</Link>
    </div>
  );
}

import Link from "next/link";
import { Logo } from "@/components/logo";
import { PromiseSteps } from "@/components/promise-steps";

export default function AuthLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="relative grid min-h-dvh lg:grid-cols-[1fr_1.1fr]">
      <div className="flex flex-col px-6 py-8 sm:px-12">
        <Link href="/" aria-label="NOVA AI ana sayfa">
          <Logo />
        </Link>
        <main className="mx-auto flex w-full max-w-sm flex-1 flex-col justify-center py-12">{children}</main>
        <p className="text-xs text-fg-subtle">© {new Date().getFullYear()} NOVA AI</p>
      </div>
      <aside className="relative hidden overflow-hidden border-l border-border bg-bg-elevated lg:block">
        <div className="nova-glow absolute inset-0" />
        <div className="relative flex h-full flex-col justify-center gap-10 p-16">
          <p className="font-display text-4xl font-semibold leading-tight tracking-tight">
            Fikrini yaz.
            <br />
            <span className="nova-gradient-text">Gerisini NOVA halletsin.</span>
          </p>
          <PromiseSteps />
        </div>
      </aside>
    </div>
  );
}

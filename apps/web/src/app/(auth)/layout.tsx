import Link from "next/link";
import { Logo } from "@/components/logo";

export default function AuthLayout({ children }: { children: React.ReactNode }) {
  return (
    <div className="relative grid min-h-dvh lg:grid-cols-[1fr_1.1fr]">
      <div className="flex flex-col px-6 py-8 sm:px-12">
        <Link href="/" aria-label="NOVA AI home">
          <Logo />
        </Link>
        <main className="mx-auto flex w-full max-w-sm flex-1 flex-col justify-center py-12">{children}</main>
        <p className="text-xs text-fg-subtle">© {new Date().getFullYear()} NOVA AI</p>
      </div>
      <aside className="relative hidden overflow-hidden border-l border-border bg-bg-elevated lg:block">
        <div className="nova-glow absolute inset-0" />
        <div className="relative flex h-full flex-col justify-center gap-8 p-16">
          <p className="font-display text-4xl font-semibold leading-tight tracking-tight">
            Describe it.
            <br />
            <span className="nova-gradient-text">NOVA builds it.</span>
          </p>
          <ul className="space-y-4 text-fg-muted">
            {[
              "Plans the architecture from a single sentence",
              "Writes real frontend, backend and database code",
              "Runs it in an isolated sandbox and fixes its own errors",
              "Ships to web, iOS and Android",
            ].map((item) => (
              <li key={item} className="flex items-start gap-3">
                <span className="nova-gradient mt-2 h-1.5 w-1.5 shrink-0 rounded-full" />
                {item}
              </li>
            ))}
          </ul>
        </div>
      </aside>
    </div>
  );
}

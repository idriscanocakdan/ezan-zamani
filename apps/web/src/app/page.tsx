import Link from "next/link";
import { Bot, Database, MonitorSmartphone, ShieldCheck, Sparkles, Wrench } from "lucide-react";
import { Logo } from "@/components/logo";
import { buttonClasses } from "@/components/ui/button";
import { getUser } from "@/lib/data";

const FEATURES = [
  { Icon: Bot, title: "Plans like an architect", body: "NOVA turns one sentence into screens, data models and an implementation plan." },
  { Icon: Sparkles, title: "Writes real code", body: "Production-grade React, React Native and backend code — yours to export." },
  { Icon: Database, title: "Backend included", body: "Database tables, auth, storage and secure access policies, generated for you." },
  { Icon: MonitorSmartphone, title: "Live preview", body: "Run every change in an isolated sandbox with desktop and mobile views." },
  { Icon: Wrench, title: "Fixes its own errors", body: "Build and runtime errors are captured and repaired automatically." },
  { Icon: ShieldCheck, title: "Secure by default", body: "Isolated execution, per-user data policies and secrets kept server-side." },
];

export default async function LandingPage() {
  const user = await getUser();
  return (
    <div className="min-h-dvh overflow-x-clip">
      <header className="mx-auto flex max-w-6xl items-center justify-between px-6 py-5">
        <Logo />
        <nav className="flex items-center gap-2">
          {user ? (
            <Link href="/dashboard" className={buttonClasses("primary", "sm")}>Open dashboard</Link>
          ) : (
            <>
              <Link href="/login" className={buttonClasses("ghost", "sm")}>Sign in</Link>
              <Link href="/signup" className={buttonClasses("primary", "sm")}>Get started</Link>
            </>
          )}
        </nav>
      </header>

      <section className="relative mx-auto max-w-4xl px-6 pb-20 pt-16 text-center sm:pt-24">
        <div className="nova-glow pointer-events-none absolute inset-x-0 top-0 h-[28rem]" />
        <div className="relative space-y-6">
          <p className="inline-flex items-center gap-2 rounded-full border border-border bg-bg-elevated px-3 py-1 text-xs font-medium text-fg-muted">
            <span className="nova-gradient h-1.5 w-1.5 rounded-full" /> AI app builder for web, iOS & Android
          </p>
          <h1 className="font-display text-4xl font-semibold leading-[1.05] tracking-tight sm:text-6xl">
            Describe your app.
            <br />
            <span className="nova-gradient-text">NOVA brings it to life.</span>
          </h1>
          <p className="mx-auto max-w-2xl text-lg text-fg-muted">
            From a single sentence to a working application — planned, coded, tested and running in minutes.
            No programming knowledge required.
          </p>
          <div className="flex flex-wrap justify-center gap-3">
            <Link href={user ? "/create" : "/signup"} className={buttonClasses("primary", "lg")}>Start building free</Link>
            <Link href="/login" className={buttonClasses("outline", "lg")}>Sign in</Link>
          </div>
        </div>
      </section>

      <section className="mx-auto grid max-w-6xl gap-4 px-6 pb-24 sm:grid-cols-2 lg:grid-cols-3">
        {FEATURES.map(({ Icon, title, body }) => (
          <div key={title} className="rounded-2xl border border-border bg-bg-elevated p-6 shadow-card">
            <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-accent-soft text-accent">
              <Icon className="h-5 w-5" />
            </span>
            <h2 className="mt-4 font-semibold">{title}</h2>
            <p className="mt-1.5 text-sm text-fg-muted">{body}</p>
          </div>
        ))}
      </section>

      <footer className="border-t border-border py-8 text-center text-xs text-fg-subtle">© {new Date().getFullYear()} NOVA AI</footer>
    </div>
  );
}

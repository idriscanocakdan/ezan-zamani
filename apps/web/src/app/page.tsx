import Link from "next/link";
import { Logo } from "@/components/logo";
import { buttonClasses } from "@/components/ui/button";
import { IdeaComposer } from "@/components/idea-composer";
import { PromiseSteps } from "@/components/promise-steps";
import { STAGES } from "@/lib/pipeline";
import { getUser } from "@/lib/data";

export default async function LandingPage() {
  const user = await getUser();
  return (
    <div className="min-h-dvh overflow-x-clip">
      <header className="mx-auto flex max-w-6xl items-center justify-between px-6 py-5">
        <Logo />
        <nav className="flex items-center gap-2">
          {user ? (
            <Link href="/dashboard" className={buttonClasses("outline", "sm")}>Uygulamalarım</Link>
          ) : (
            <Link href="/login" className={buttonClasses("ghost", "sm")}>Giriş yap</Link>
          )}
        </nav>
      </header>

      <section className="relative mx-auto max-w-3xl px-6 pb-16 pt-10 sm:pt-16">
        <div className="nova-glow pointer-events-none absolute inset-x-0 top-0 h-[28rem]" />
        <div className="relative space-y-8">
          <div className="space-y-5 text-center">
            <h1 className="font-display text-4xl font-semibold leading-[1.05] tracking-tight sm:text-6xl">
              Fikrini yaz.
              <br />
              <span className="nova-gradient-text">Uygulaman hazır olsun.</span>
              <br />
              Yayınla.
            </h1>
            <p className="mx-auto max-w-xl text-lg text-fg-muted">
              Kod yazmadan, teknik bilgi olmadan. NOVA fikrini planlar, gerçek bir uygulama olarak geliştirir,
              test eder ve App Store ile Google Play&apos;e hazırlar.
            </p>
          </div>
          <IdeaComposer />
        </div>
      </section>

      <section className="mx-auto max-w-5xl px-6 pb-16">
        <PromiseSteps layout="horizontal" />
      </section>

      <section className="mx-auto max-w-5xl px-6 pb-24">
        <h2 className="mb-2 text-center font-display text-2xl font-semibold tracking-tight">Fikirden mağazaya 8 adım — hepsini NOVA yapar</h2>
        <p className="mb-8 text-center text-sm text-fg-muted">
          Her adım gerçekten tamamlandığında işaretlenir. Doğrulanmadan hiçbir şey “bitti” görünmez.
        </p>
        <ol className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4">
          {STAGES.map((s, i) => (
            <li key={s.key} className="rounded-2xl border border-border bg-bg-elevated p-4 shadow-card">
              <p className="text-xs font-semibold uppercase tracking-wider text-accent">Adım {i + 1}</p>
              <p className="mt-1 font-semibold">{s.label}</p>
              <p className="mt-1 text-sm text-fg-muted">{s.description}</p>
            </li>
          ))}
        </ol>
      </section>

      <footer className="border-t border-border py-8 text-center text-xs text-fg-subtle">© {new Date().getFullYear()} NOVA AI</footer>
    </div>
  );
}

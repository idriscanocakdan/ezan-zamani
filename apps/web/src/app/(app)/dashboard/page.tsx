import type { Metadata } from "next";
import Link from "next/link";
import { getDashboardStats, getProfile, listProjects } from "@/lib/data";
import { IdeaComposer } from "@/components/idea-composer";
import { ProjectCard } from "@/components/projects/project-card";
import { Alert } from "@/components/ui/alert";
import { formatNumber } from "@/lib/utils";

export const metadata: Metadata = { title: "Ana sayfa" };

export default async function DashboardPage({ searchParams }: { searchParams: Promise<{ password?: string; error?: string }> }) {
  const [profile, stats, recent, sp] = await Promise.all([
    getProfile(),
    getDashboardStats(),
    listProjects({ limit: 6 }),
    searchParams,
  ]);
  const firstName = profile.full_name?.split(" ")[0];

  return (
    <div className="space-y-12">
      {sp.password === "updated" && <Alert tone="success">Şifren güncellendi.</Alert>}
      {sp.error && <Alert>{sp.error.slice(0, 200)}</Alert>}

      <section className="relative">
        <div className="nova-glow pointer-events-none absolute inset-x-0 -top-10 h-64" />
        <div className="relative mx-auto max-w-3xl space-y-6">
          <div className="space-y-2 text-center">
            <p className="text-sm font-medium text-fg-muted">{firstName ? `Merhaba ${firstName}` : "Merhaba"} 👋</p>
            <h1 className="font-display text-3xl font-semibold tracking-tight sm:text-4xl">
              Bugün hangi <span className="nova-gradient-text">uygulamayı</span> yapalım?
            </h1>
          </div>
          <IdeaComposer autoFocus={recent.length === 0} />
        </div>
      </section>

      {recent.length > 0 && (
        <section className="space-y-4">
          <div className="flex items-center justify-between">
            <h2 className="font-display text-lg font-semibold">Uygulamaların</h2>
            <Link href="/projects" className="text-sm font-medium text-accent hover:underline">
              Tümü
            </Link>
          </div>
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {recent.map((p) => (
              <ProjectCard key={p.id} project={p} />
            ))}
          </div>
        </section>
      )}

      <p className="text-center text-xs text-fg-subtle" data-testid="usage-line">
        {formatNumber(stats.credit_balance)} kredi · {stats.active_projects}/{stats.max_active_projects} aktif uygulama ·{" "}
        {stats.published_apps} yayında
      </p>
    </div>
  );
}

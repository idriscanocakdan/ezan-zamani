import type { Metadata } from "next";
import Link from "next/link";
import { FolderKanban } from "lucide-react";
import { listProjects } from "@/lib/data";
import { PageHeader } from "@/components/app/page-header";
import { ProjectThumb } from "@/components/projects/project-card";
import { ProjectActions } from "@/components/projects/project-actions";
import { StageBadge } from "@/components/projects/status-badge";
import { buttonClasses } from "@/components/ui/button";
import { Card } from "@/components/ui/card";
import { cn, timeAgo } from "@/lib/utils";

export const metadata: Metadata = { title: "Uygulamalarım" };

export default async function ProjectsPage({ searchParams }: { searchParams: Promise<{ view?: string }> }) {
  const { view } = await searchParams;
  const archived = view === "archived";
  const projects = await listProjects({ archived });

  return (
    <div>
      <PageHeader
        title="Uygulamalarım"
        description="NOVA ile oluşturduğun tüm uygulamalar."
        action={<Link href="/dashboard" className={buttonClasses("primary")}>+ Yeni uygulama</Link>}
      />

      <div className="mb-6 inline-flex rounded-xl bg-bg-subtle p-1 text-sm" role="tablist">
        {[
          { label: "Aktif", href: "/projects", on: !archived },
          { label: "Arşiv", href: "/projects?view=archived", on: archived },
        ].map((t) => (
          <Link
            key={t.label}
            href={t.href}
            role="tab"
            aria-selected={t.on}
            className={cn("rounded-lg px-4 py-1.5 font-medium", t.on ? "bg-bg-elevated shadow-sm" : "text-fg-muted")}
          >
            {t.label}
          </Link>
        ))}
      </div>

      {projects.length === 0 ? (
        <Card className="flex flex-col items-center gap-2 px-6 py-16 text-center">
          <FolderKanban className="h-8 w-8 text-fg-subtle" />
          <p className="font-medium">{archived ? "Arşivde uygulama yok" : "Henüz uygulaman yok"}</p>
          {!archived && (
            <Link href="/dashboard" className={buttonClasses("primary", "md", "mt-3")}>Hayalindeki uygulamayı oluştur</Link>
          )}
        </Card>
      ) : (
        <ul className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {projects.map((p) => (
            <li key={p.id} className="rounded-2xl border border-border bg-bg-elevated p-2.5 shadow-card" data-testid="project-row">
              <Link href={`/projects/${p.id}`} aria-label={`${p.name} uygulamasını aç`}>
                <ProjectThumb project={p} />
              </Link>
              <div className="flex items-start justify-between gap-2 px-1.5 pb-1 pt-3">
                <div className="min-w-0 space-y-1">
                  <Link href={`/projects/${p.id}`} className="block truncate text-sm font-semibold hover:underline">
                    {p.name}
                  </Link>
                  <div className="flex flex-wrap items-center gap-2">
                    <StageBadge project={p} />
                    <span className="text-xs text-fg-subtle">{timeAgo(p.updated_at)}</span>
                  </div>
                </div>
                <ProjectActions project={p} />
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  );
}

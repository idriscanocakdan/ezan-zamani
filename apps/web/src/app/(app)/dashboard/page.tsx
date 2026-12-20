import type { Metadata } from "next";
import Link from "next/link";
import { FolderKanban, Gem, Rocket, Zap } from "lucide-react";
import { getDashboardStats, getProfile, listProjects } from "@/lib/data";
import { PromptComposer, EXAMPLE_PROMPTS } from "@/components/projects/prompt-composer";
import { ProjectCard } from "@/components/projects/project-card";
import { Card } from "@/components/ui/card";
import { Alert } from "@/components/ui/alert";
import { formatNumber } from "@/lib/utils";

export const metadata: Metadata = { title: "Home" };

function greeting(date = new Date()) {
  const h = date.getHours();
  return h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening";
}

export default async function DashboardPage({ searchParams }: { searchParams: Promise<{ password?: string }> }) {
  const [profile, stats, recent, sp] = await Promise.all([
    getProfile(),
    getDashboardStats(),
    listProjects({ limit: 6 }),
    searchParams,
  ]);
  const firstName = profile.full_name?.split(" ")[0] || "there";

  const statCards = [
    { label: "Credits left", value: formatNumber(stats.credit_balance), Icon: Gem, href: "/credits", testId: "stat-credits" },
    { label: "Active projects", value: `${stats.active_projects} / ${stats.max_active_projects}`, Icon: FolderKanban, href: "/projects", testId: "stat-active" },
    { label: "Live apps", value: formatNumber(stats.ready_projects), Icon: Rocket, href: "/projects", testId: "stat-live" },
    { label: "Credits used (30d)", value: formatNumber(stats.credits_spent_30d), Icon: Zap, href: "/credits", testId: "stat-used" },
  ];

  return (
    <div className="space-y-10">
      {sp.password === "updated" && <Alert tone="success">Your password was updated.</Alert>}

      <section className="relative">
        <div className="nova-glow pointer-events-none absolute inset-x-0 -top-10 h-64" />
        <div className="relative mx-auto max-w-3xl space-y-6 text-center">
          <div className="space-y-2">
            <p className="text-sm font-medium text-fg-muted">
              {greeting()}, {firstName}
            </p>
            <h1 className="font-display text-3xl font-semibold tracking-tight sm:text-4xl">
              What do you want to <span className="nova-gradient-text">build</span> today?
            </h1>
          </div>
          <div className="text-left">
            <PromptComposer examples={EXAMPLE_PROMPTS} />
          </div>
        </div>
      </section>

      <section aria-label="Usage" className="grid grid-cols-2 gap-3 lg:grid-cols-4">
        {statCards.map(({ label, value, Icon, href, testId }) => (
          <Link key={label} href={href}>
            <Card className="p-4 transition-colors hover:border-border-strong">
              <div className="flex items-center justify-between text-xs text-fg-muted">
                {label}
                <Icon className="h-4 w-4 text-fg-subtle" />
              </div>
              <p className="mt-2 font-display text-2xl font-semibold" data-testid={testId}>
                {value}
              </p>
            </Card>
          </Link>
        ))}
      </section>

      <section className="space-y-4">
        <div className="flex items-center justify-between">
          <h2 className="font-display text-lg font-semibold">Recent projects</h2>
          {recent.length > 0 && (
            <Link href="/projects" className="text-sm font-medium text-accent hover:underline">
              View all
            </Link>
          )}
        </div>
        {recent.length === 0 ? (
          <Card className="flex flex-col items-center gap-2 px-6 py-12 text-center">
            <FolderKanban className="h-8 w-8 text-fg-subtle" />
            <p className="font-medium">No projects yet</p>
            <p className="max-w-sm text-sm text-fg-muted">
              Describe an app above and NOVA will create your first project.
            </p>
          </Card>
        ) : (
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {recent.map((p) => (
              <ProjectCard key={p.id} project={p} />
            ))}
          </div>
        )}
      </section>
    </div>
  );
}

import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, Rocket } from "lucide-react";
import { z } from "zod";
import { getProfile, getProject, getWorkspace } from "@/lib/data";
import { aiEngineStatus } from "@/lib/ai-engine";
import { computeStageStates, currentStage } from "@/lib/pipeline";
import { ProjectActions } from "@/components/projects/project-actions";
import { StageBadge } from "@/components/projects/status-badge";
import { StageTracker } from "@/components/workspace/stage-tracker";
import { Conversation } from "@/components/workspace/conversation";
import { SidePanel } from "@/components/workspace/side-panel";
import { buttonClasses } from "@/components/ui/button";

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) return { title: "Uygulama" };
  const project = await getProject(id);
  return { title: project?.name ?? "Uygulama" };
}

export default async function WorkspacePage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) notFound();
  const project = await getProject(id); // RLS: null for projects you don't own
  if (!project) notFound();

  const [ws, profile] = await Promise.all([getWorkspace(id), getProfile()]);
  const states = computeStageStates(ws.runs);
  const current = currentStage(states);
  const previewRun = [...ws.runs].reverse().find((r) => r.stage === "preview" && r.status === "succeeded");
  // Evidence is written only by the server; previews must live on their own https origin.
  const rawPreview = (previewRun?.evidence as { preview_url?: string } | undefined)?.preview_url;
  const previewUrl = rawPreview && /^https:\/\//.test(rawPreview) ? rawPreview : null;

  return (
    <div className="space-y-4">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div className="flex min-w-0 items-center gap-3">
          <Link href="/projects" aria-label="Uygulamalarım" className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg hover:bg-bg-subtle">
            <ArrowLeft className="h-4 w-4" />
          </Link>
          <div className="min-w-0">
            <h1 className="truncate font-display text-xl font-semibold tracking-tight sm:text-2xl" data-testid="project-name">{project.name}</h1>
            <StageBadge project={project} />
          </div>
        </div>
        <div className="flex items-center gap-2">
          <Link href={`/projects/${project.id}/publish`} className={buttonClasses("outline", "sm")}>
            <Rocket className="h-4 w-4" /> Yayınla
          </Link>
          <ProjectActions project={project} redirectAfterDelete />
        </div>
      </div>

      <StageTracker states={states} current={current} />

      <div className="grid gap-4 lg:h-[calc(100dvh-15rem)] lg:min-h-[560px] lg:grid-cols-[minmax(0,1fr)_minmax(0,1.05fr)]">
        <section aria-label="NOVA ile konuşma" className="min-h-[420px] overflow-hidden rounded-2xl border border-border bg-bg-elevated shadow-card">
          <Conversation messages={ws.messages} plan={ws.plan} userName={profile.full_name || profile.email} engine={aiEngineStatus()} />
        </section>
        <section aria-label="Önizleme ve proje dosyaları" className="min-h-[420px] overflow-hidden rounded-2xl border border-border bg-bg-elevated shadow-card">
          <SidePanel files={ws.files} versions={ws.versions} previewUrl={previewUrl} />
        </section>
      </div>
    </div>
  );
}

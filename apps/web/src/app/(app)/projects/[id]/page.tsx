import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowLeft, Bot, FileCode2, MonitorSmartphone } from "lucide-react";
import { z } from "zod";
import { getProject } from "@/lib/data";
import { ProjectActions } from "@/components/projects/project-actions";
import { StatusBadge } from "@/components/projects/status-badge";
import { Card, CardContent } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";
import { timeAgo } from "@/lib/utils";

export async function generateMetadata({ params }: { params: Promise<{ id: string }> }): Promise<Metadata> {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) return { title: "Project" };
  const project = await getProject(id);
  return { title: project?.name ?? "Project" };
}

const PLATFORM_LABEL = { web: "Web", mobile: "iOS & Android", universal: "Web + Mobile" } as const;

export default async function ProjectPage({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  if (!z.uuid().safeParse(id).success) notFound();
  const project = await getProject(id); // RLS: returns null for projects you don't own
  if (!project) notFound();

  return (
    <div className="space-y-6">
      <Link href="/projects" className="inline-flex items-center gap-1.5 text-sm text-fg-muted hover:text-fg">
        <ArrowLeft className="h-4 w-4" /> My Projects
      </Link>

      <div className="flex items-start justify-between gap-4">
        <div className="space-y-2">
          <h1 className="font-display text-2xl font-semibold tracking-tight sm:text-3xl" data-testid="project-name">
            {project.name}
          </h1>
          <div className="flex flex-wrap items-center gap-2 text-sm text-fg-muted">
            <StatusBadge status={project.status} />
            <Badge>{PLATFORM_LABEL[project.platform]}</Badge>
            <span>Created {timeAgo(project.created_at)}</span>
          </div>
        </div>
        <ProjectActions project={project} redirectAfterDelete />
      </div>

      <Card>
        <CardContent className="space-y-2">
          <p className="text-xs font-semibold uppercase tracking-wider text-fg-subtle">Your request</p>
          <p className="whitespace-pre-wrap text-fg" data-testid="project-prompt">{project.prompt || "—"}</p>
        </CardContent>
      </Card>

      <div className="grid gap-4 md:grid-cols-3">
        {[
          { Icon: Bot, title: "AI workspace", body: "Chat with NOVA to plan, generate and refine this app with streaming responses." },
          { Icon: FileCode2, title: "Files & versions", body: "Browse generated source, edit files and restore any previous version." },
          { Icon: MonitorSmartphone, title: "Live preview", body: "Run the app in an isolated sandbox with desktop and mobile previews." },
        ].map(({ Icon, title, body }) => (
          <Card key={title} className="p-5">
            <Icon className="h-5 w-5 text-accent" />
            <p className="mt-3 text-sm font-semibold">{title}</p>
            <p className="mt-1 text-sm text-fg-muted">{body}</p>
            <Badge className="mt-3">In development</Badge>
          </Card>
        ))}
      </div>
      <p className="text-sm text-fg-subtle">
        Your project and request are saved. The AI generation workspace is being built next; this project will open
        in it automatically once it ships.
      </p>
    </div>
  );
}

import Link from "next/link";
import { Globe, Layers, Smartphone } from "lucide-react";
import type { Project } from "@/lib/data";
import { timeAgo } from "@/lib/utils";
import { StatusBadge } from "./status-badge";

const PLATFORM_ICON = { web: Globe, mobile: Smartphone, universal: Layers } as const;

/** Deterministic gradient thumbnail until real preview screenshots exist (Phase 3). */
function hue(id: string) {
  let h = 0;
  for (let i = 0; i < id.length; i++) h = (h * 31 + id.charCodeAt(i)) % 360;
  return h;
}

export function ProjectThumb({ project }: { project: Project }) {
  const h = hue(project.id);
  const Icon = PLATFORM_ICON[project.platform];
  return (
    <div
      className="relative flex aspect-[16/10] items-center justify-center overflow-hidden rounded-xl"
      style={{ background: `linear-gradient(135deg, hsl(${h} 70% 60% / .9), hsl(${(h + 60) % 360} 70% 55% / .9))` }}
      aria-hidden
    >
      <span className="font-display text-4xl font-semibold text-white/90 drop-shadow">
        {project.name.charAt(0).toUpperCase()}
      </span>
      <span className="absolute right-2 top-2 flex h-7 w-7 items-center justify-center rounded-lg bg-black/20 text-white backdrop-blur">
        <Icon className="h-3.5 w-3.5" />
      </span>
    </div>
  );
}

export function ProjectCard({ project }: { project: Project }) {
  return (
    <Link
      href={`/projects/${project.id}`}
      className="group block rounded-2xl border border-border bg-bg-elevated p-2.5 shadow-card transition-all hover:-translate-y-0.5 hover:border-border-strong"
      data-testid="project-card"
    >
      <ProjectThumb project={project} />
      <div className="space-y-1.5 px-1.5 pb-1 pt-3">
        <div className="flex items-start justify-between gap-2">
          <h3 className="truncate text-sm font-semibold">{project.name}</h3>
          <StatusBadge status={project.status} />
        </div>
        <p className="text-xs text-fg-subtle">Edited {timeAgo(project.updated_at)}</p>
      </div>
    </Link>
  );
}

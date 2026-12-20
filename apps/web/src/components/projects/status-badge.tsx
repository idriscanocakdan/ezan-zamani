import { Badge } from "@/components/ui/badge";
import type { Project } from "@/lib/data";
import { stageLabel, STAGES } from "@/lib/pipeline";

/** Shows where the project is in the 8-stage flow. "Yayında" only when the server verified it. */
export function StageBadge({ project, published = false }: { project: Pick<Project, "stage" | "status" | "archived_at">; published?: boolean }) {
  if (project.archived_at) return <Badge>Arşivde</Badge>;
  if (published) return <Badge tone="success"><Dot /> Yayında</Badge>;
  if (project.status === "error") return <Badge tone="danger"><Dot /> Dikkat gerekiyor</Badge>;
  const idx = STAGES.findIndex((s) => s.key === project.stage);
  const tone = project.status === "generating" || project.status === "building" ? "accent" : project.status === "ready" ? "success" : "neutral";
  return (
    <Badge tone={tone}>
      <Dot /> {idx + 1}/8 · {stageLabel(project.stage)}
    </Badge>
  );
}

function Dot() {
  return <span className="h-1.5 w-1.5 rounded-full bg-current" aria-hidden />;
}

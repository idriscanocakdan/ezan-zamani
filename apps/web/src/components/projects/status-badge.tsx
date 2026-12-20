import { Badge } from "@/components/ui/badge";
import type { Database } from "@/lib/database.types";

type Status = Database["public"]["Enums"]["project_status"];

const MAP: Record<Status, { label: string; tone: "neutral" | "accent" | "success" | "warning" | "danger" }> = {
  draft: { label: "Draft", tone: "neutral" },
  generating: { label: "Generating", tone: "accent" },
  building: { label: "Building", tone: "accent" },
  ready: { label: "Live", tone: "success" },
  error: { label: "Needs attention", tone: "danger" },
  archived: { label: "Archived", tone: "neutral" },
};

export function StatusBadge({ status }: { status: Status }) {
  const s = MAP[status];
  return (
    <Badge tone={s.tone}>
      <span className="h-1.5 w-1.5 rounded-full bg-current" aria-hidden />
      {s.label}
    </Badge>
  );
}

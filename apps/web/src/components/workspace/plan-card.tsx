import { CheckCircle2 } from "lucide-react";
import type { ProjectPlan } from "@/lib/data";
import { approvePlan } from "@/app/(app)/projects/[id]/actions";
import { SubmitButton } from "@/components/ui/submit-button";

type Spec = { screens?: { name: string }[] | string[]; features?: string[]; platforms?: string[] };

function names(list: Spec["screens"]): string[] {
  return (list ?? []).map((s) => (typeof s === "string" ? s : s.name)).filter(Boolean);
}

/** The AI's plan, in plain language, with a single action: approve and build. */
export function PlanCard({ plan }: { plan: ProjectPlan }) {
  const spec = (plan.spec ?? {}) as Spec;
  const screens = names(spec.screens);
  return (
    <div className="space-y-4 rounded-2xl border border-accent/30 bg-bg-elevated p-5" data-testid="plan-card">
      <div>
        <p className="text-xs font-semibold uppercase tracking-wider text-accent">Uygulama planı · v{plan.version}</p>
        <p className="mt-1 text-sm">{plan.summary}</p>
      </div>
      {screens.length > 0 && (
        <div>
          <p className="mb-1.5 text-xs font-semibold text-fg-muted">Ekranlar</p>
          <ul className="flex flex-wrap gap-1.5">{screens.map((s) => <li key={s} className="rounded-lg bg-bg-subtle px-2 py-1 text-xs">{s}</li>)}</ul>
        </div>
      )}
      {(spec.features ?? []).length > 0 && (
        <div>
          <p className="mb-1.5 text-xs font-semibold text-fg-muted">Özellikler</p>
          <ul className="list-inside list-disc text-sm text-fg-muted">{spec.features!.map((f) => <li key={f}>{f}</li>)}</ul>
        </div>
      )}
      {plan.approved_at ? (
        <p className="flex items-center gap-1.5 text-sm font-medium text-success"><CheckCircle2 className="h-4 w-4" /> Onaylandı</p>
      ) : (
        <form action={approvePlan}>
          <input type="hidden" name="planId" value={plan.id} />
          <input type="hidden" name="projectId" value={plan.project_id} />
          <SubmitButton className="w-full sm:w-auto">Planı onayla ve oluştur</SubmitButton>
        </form>
      )}
    </div>
  );
}

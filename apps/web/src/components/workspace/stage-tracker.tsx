import { AlertCircle, Check, Loader2, MessageCircleQuestion } from "lucide-react";
import { STAGES, type StageState, type PipelineStage } from "@/lib/pipeline";
import { cn } from "@/lib/utils";

const STATE_LABEL: Record<StageState, string> = {
  done: "Tamamlandı",
  running: "Sürüyor",
  waiting: "Cevabını bekliyor",
  failed: "Sorun var",
  upcoming: "Sırada",
};

export function StageTracker({ states, current }: { states: { key: PipelineStage; state: StageState }[]; current: PipelineStage }) {
  return (
    <ol className="flex gap-1.5 overflow-x-auto pb-1" aria-label="Uygulama ilerlemesi" data-testid="stage-tracker">
      {STAGES.map((stage, i) => {
        const state = states.find((s) => s.key === stage.key)?.state ?? "upcoming";
        const isCurrent = stage.key === current;
        return (
          <li
            key={stage.key}
            data-stage={stage.key}
            data-state={state}
            aria-current={isCurrent ? "step" : undefined}
            title={`${stage.label}: ${STATE_LABEL[state]} — ${stage.description}`}
            className={cn(
              "flex min-w-[7.5rem] flex-1 items-center gap-2 rounded-xl border px-2.5 py-2 text-xs",
              isCurrent ? "border-accent/50 bg-accent-soft" : "border-border bg-bg-elevated",
            )}
          >
            <span
              className={cn(
                "flex h-6 w-6 shrink-0 items-center justify-center rounded-full text-[11px] font-semibold",
                state === "done" && "bg-success text-white",
                state === "running" && "bg-accent text-white",
                state === "waiting" && "bg-warning text-white",
                state === "failed" && "bg-danger text-white",
                state === "upcoming" && "bg-bg-subtle text-fg-subtle",
              )}
            >
              {state === "done" ? <Check className="h-3.5 w-3.5" /> :
               state === "running" ? <Loader2 className="h-3.5 w-3.5 animate-spin" /> :
               state === "waiting" ? <MessageCircleQuestion className="h-3.5 w-3.5" /> :
               state === "failed" ? <AlertCircle className="h-3.5 w-3.5" /> : i + 1}
            </span>
            <span className="min-w-0">
              <span className="block font-semibold leading-tight">{stage.label}</span>
              <span className="block truncate text-fg-subtle">{STATE_LABEL[state]}</span>
            </span>
          </li>
        );
      })}
    </ol>
  );
}

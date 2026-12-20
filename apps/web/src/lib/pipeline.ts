import type { Database } from "@/lib/database.types";

export type PipelineStage = Database["public"]["Enums"]["pipeline_stage"];
export type RunStatus = Database["public"]["Enums"]["run_status"];

export const STAGES: { key: PipelineStage; label: string; description: string }[] = [
  { key: "idea", label: "Fikir", description: "Fikrini anlattın." },
  { key: "plan", label: "Plan", description: "AI ekranları, özellikleri ve mimariyi belirler." },
  { key: "build", label: "Geliştirme", description: "Gerçek kod, veritabanı ve giriş sistemi oluşturulur." },
  { key: "preview", label: "Önizleme", description: "Uygulaman canlı olarak çalıştırılır." },
  { key: "repair", label: "Onarım", description: "Hatalar bulunur ve otomatik düzeltilir." },
  { key: "test", label: "Test", description: "Tüm akışlar gerçek cihaz ortamında test edilir." },
  { key: "package", label: "Paketleme", description: "iOS ve Android build'leri hazırlanır." },
  { key: "publish", label: "Yayın", description: "App Store ve Google Play'e gönderilir." },
];

export type StageState = "done" | "running" | "waiting" | "failed" | "upcoming";

export type RunLike = { stage: PipelineStage; status: RunStatus; created_at: string };

/**
 * Derive what to show for each stage strictly from recorded runs.
 * A stage is "done" only if a succeeded run exists (the DB guarantees succeeded runs carry evidence).
 * The idea stage is done by definition: the project and its first message exist.
 */
export function computeStageStates(runs: RunLike[]): { key: PipelineStage; state: StageState }[] {
  const latest = new Map<PipelineStage, RunLike>();
  const succeeded = new Set<PipelineStage>();
  for (const run of runs) {
    if (run.status === "succeeded") succeeded.add(run.stage);
    const prev = latest.get(run.stage);
    if (!prev || prev.created_at < run.created_at) latest.set(run.stage, run);
  }

  return STAGES.map(({ key }) => {
    if (key === "idea") return { key, state: "done" as const };
    const run = latest.get(key);
    if (run) {
      switch (run.status) {
        case "running":
        case "queued":
          return { key, state: "running" as const };
        case "waiting_for_user":
          return { key, state: "waiting" as const };
        case "failed":
          return { key, state: succeeded.has(key) ? ("done" as const) : ("failed" as const) };
        case "succeeded":
          return { key, state: "done" as const };
        case "canceled":
          break;
      }
    }
    return { key, state: succeeded.has(key) ? ("done" as const) : ("upcoming" as const) };
  });
}

/** The stage the user should look at: first stage that is not done. */
export function currentStage(states: { key: PipelineStage; state: StageState }[]): PipelineStage {
  return states.find((s) => s.state !== "done")?.key ?? "publish";
}

export function stageLabel(stage: PipelineStage) {
  return STAGES.find((s) => s.key === stage)?.label ?? stage;
}

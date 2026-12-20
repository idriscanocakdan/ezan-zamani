import { describe, expect, it } from "vitest";
import { computeStageStates, currentStage, STAGES, stageLabel, type RunLike } from "@/lib/pipeline";

const run = (stage: RunLike["stage"], status: RunLike["status"], minute: number): RunLike => ({
  stage,
  status,
  created_at: `2026-12-20T10:${String(minute).padStart(2, "0")}:00Z`,
});
const stateOf = (runs: RunLike[], key: string) => computeStageStates(runs).find((s) => s.key === key)!.state;

describe("pipeline stages", () => {
  it("has exactly the 8 stages of the promise, in order", () => {
    expect(STAGES.map((s) => s.key)).toEqual(["idea", "plan", "build", "preview", "repair", "test", "package", "publish"]);
  });

  it("a new project has only the idea done — nothing else is claimed", () => {
    const states = computeStageStates([]);
    expect(states[0]).toEqual({ key: "idea", state: "done" });
    expect(states.slice(1).every((s) => s.state === "upcoming")).toBe(true);
    expect(currentStage(states)).toBe("plan");
  });

  it("only a succeeded run marks a stage done", () => {
    expect(stateOf([run("plan", "running", 1)], "plan")).toBe("running");
    expect(stateOf([run("plan", "queued", 1)], "plan")).toBe("running");
    expect(stateOf([run("plan", "waiting_for_user", 1)], "plan")).toBe("waiting");
    expect(stateOf([run("plan", "failed", 1)], "plan")).toBe("failed");
    expect(stateOf([run("plan", "canceled", 1)], "plan")).toBe("upcoming");
    expect(stateOf([run("plan", "succeeded", 1)], "plan")).toBe("done");
  });

  it("uses the latest run, but a later failed retry does not undo verified success", () => {
    expect(stateOf([run("build", "failed", 1), run("build", "running", 2)], "build")).toBe("running");
    expect(stateOf([run("build", "succeeded", 1), run("build", "failed", 2)], "build")).toBe("done");
    expect(stateOf([run("build", "succeeded", 1), run("build", "running", 2)], "build")).toBe("running");
  });

  it("current stage is the first stage not done", () => {
    const states = computeStageStates([run("plan", "succeeded", 1), run("build", "failed", 2)]);
    expect(currentStage(states)).toBe("build");
    expect(stageLabel("build")).toBe("Geliştirme");
  });
});

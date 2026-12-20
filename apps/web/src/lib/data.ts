import "server-only";
import { cache } from "react";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import type { Database } from "@/lib/database.types";

export type Project = Database["public"]["Tables"]["projects"]["Row"];
export type Plan = Database["public"]["Tables"]["plans"]["Row"];
export type CreditTransaction = Database["public"]["Tables"]["credit_transactions"]["Row"];
export type Profile = Database["public"]["Tables"]["profiles"]["Row"];

export type DashboardStats = {
  total_projects: number;
  active_projects: number;
  ready_projects: number;
  published_apps: number;
  credit_balance: number;
  credits_spent_30d: number;
  plan_id: string;
  max_active_projects: number;
};

/** Validated current user (one auth-server round trip per request). */
export const getUser = cache(async () => {
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  return user;
});

export const requireUser = cache(async () => {
  const user = await getUser();
  if (!user) redirect("/login");
  return user;
});

export const getProfile = cache(async (): Promise<Profile> => {
  const user = await requireUser();
  const supabase = await createClient();
  const { data, error } = await supabase.from("profiles").select("*").eq("id", user.id).single();
  if (error || !data) throw new Error("Profile not found");
  return data;
});

export async function getDashboardStats(): Promise<DashboardStats> {
  const supabase = await createClient();
  const { data, error } = await supabase.rpc("get_dashboard_stats");
  if (error) throw error;
  return data as unknown as DashboardStats;
}

export async function listProjects(opts: { archived?: boolean; limit?: number } = {}): Promise<Project[]> {
  const supabase = await createClient();
  let q = supabase.from("projects").select("*").order("updated_at", { ascending: false });
  q = opts.archived ? q.not("archived_at", "is", null) : q.is("archived_at", null);
  if (opts.limit) q = q.limit(opts.limit);
  const { data, error } = await q;
  if (error) throw error;
  return data;
}

export async function getProject(id: string): Promise<Project | null> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("projects").select("*").eq("id", id).maybeSingle();
  if (error) throw error;
  return data;
}

export async function listCreditTransactions(limit = 50): Promise<CreditTransaction[]> {
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("credit_transactions")
    .select("*")
    .order("created_at", { ascending: false })
    .limit(limit);
  if (error) throw error;
  return data;
}

export async function listPlans(): Promise<Plan[]> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("plans").select("*").eq("is_active", true).order("sort_order");
  if (error) throw error;
  return data;
}

export async function getSubscription() {
  const supabase = await createClient();
  const { data, error } = await supabase.from("subscriptions").select("*, plans(*)").maybeSingle();
  if (error) throw error;
  return data;
}

export type Message = Database["public"]["Tables"]["project_messages"]["Row"];
export type PipelineRun = Database["public"]["Tables"]["pipeline_runs"]["Row"];
export type ProjectPlan = Database["public"]["Tables"]["project_plans"]["Row"];
export type AppConfig = Database["public"]["Tables"]["app_configs"]["Row"];
export type MobileBuild = Database["public"]["Tables"]["mobile_builds"]["Row"];
export type StoreSubmission = Database["public"]["Tables"]["store_submissions"]["Row"];
export type StoreAsset = Database["public"]["Tables"]["store_assets"]["Row"];

/** Everything the conversation-first workspace needs, in one round of parallel queries (RLS-scoped). */
export async function getWorkspace(projectId: string) {
  const supabase = await createClient();
  const [messages, runs, plan, files, versions] = await Promise.all([
    supabase.from("project_messages").select("*").eq("project_id", projectId).order("created_at"),
    supabase.from("pipeline_runs").select("*").eq("project_id", projectId).order("created_at"),
    supabase.from("project_plans").select("*").eq("project_id", projectId).order("version", { ascending: false }).limit(1).maybeSingle(),
    supabase.from("project_files").select("path, size_bytes, updated_at").eq("project_id", projectId).order("path"),
    supabase.from("project_versions").select("id, version, message, created_at").eq("project_id", projectId).order("version", { ascending: false }),
  ]);
  for (const r of [messages, runs, plan, files, versions]) if (r.error) throw r.error;
  return {
    messages: messages.data ?? [],
    runs: runs.data ?? [],
    plan: plan.data,
    files: files.data ?? [],
    versions: versions.data ?? [],
  };
}

export type StoreConnection = {
  provider: "apple" | "google";
  status: Database["public"]["Enums"]["connection_status"];
  account_label: string | null;
  account_id: string | null;
  verified_at: string | null;
  last_error: string | null;
};

/** Everything the publish screen needs. Store connection secrets are never selectable. */
export async function getPublishData(projectId: string) {
  const supabase = await createClient();
  const [config, assets, builds, submissions, connections, testRun] = await Promise.all([
    supabase.from("app_configs").select("*").eq("project_id", projectId).maybeSingle(),
    supabase.from("store_assets").select("*").eq("project_id", projectId).order("created_at"),
    supabase.from("mobile_builds").select("*").eq("project_id", projectId).order("created_at", { ascending: false }),
    supabase.from("store_submissions").select("*").eq("project_id", projectId).order("created_at", { ascending: false }),
    supabase.from("store_connections").select("provider, status, account_label, account_id, verified_at, last_error"),
    supabase.from("pipeline_runs").select("id").eq("project_id", projectId).eq("stage", "test").eq("status", "succeeded").limit(1),
  ]);
  for (const r of [config, assets, builds, submissions, connections, testRun]) if (r.error) throw r.error;
  return {
    config: config.data,
    assets: assets.data ?? [],
    builds: builds.data ?? [],
    submissions: submissions.data ?? [],
    connections: (connections.data ?? []) as StoreConnection[],
    testPassed: (testRun.data ?? []).length > 0,
  };
}

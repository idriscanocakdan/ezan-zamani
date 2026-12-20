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
  q = opts.archived ? q.eq("status", "archived") : q.neq("status", "archived");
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

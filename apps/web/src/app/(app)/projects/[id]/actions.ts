"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { createClient } from "@/lib/supabase/server";
import { requireUser } from "@/lib/data";

const approveSchema = z.object({ planId: z.uuid(), projectId: z.uuid() });

export async function approvePlan(formData: FormData) {
  await requireUser();
  const parsed = approveSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return;
  const supabase = await createClient();
  // Ownership is checked inside the function; it raises for anyone but the owner.
  await supabase.rpc("approve_project_plan", { p_plan_id: parsed.data.planId });
  revalidatePath(`/projects/${parsed.data.projectId}`);
}

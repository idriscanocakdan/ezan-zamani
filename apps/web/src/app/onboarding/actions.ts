"use server";

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { requireUser } from "@/lib/data";
import { friendlyDbError } from "@/lib/errors";
import { type ActionState, fieldErrors, profileSchema } from "@/lib/validation";

export async function completeOnboarding(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  const parsed = profileSchema.safeParse({ fullName: formData.get("fullName") });
  if (!parsed.success) return { error: "Please enter your name.", fieldErrors: fieldErrors(parsed.error) };

  const supabase = await createClient();
  const { error } = await supabase
    .from("profiles")
    .update({ full_name: parsed.data.fullName, onboarded_at: new Date().toISOString() })
    .eq("id", user.id);
  if (error) return { error: friendlyDbError(error) };
  redirect("/dashboard");
}

"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { requireUser } from "@/lib/data";
import { friendlyDbError } from "@/lib/errors";
import {
  type ActionState,
  createProjectSchema,
  fieldErrors,
  projectIdSchema,
  projectNameFromPrompt,
  renameProjectSchema,
} from "@/lib/validation";

export async function createProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  const parsed = createProjectSchema.safeParse({
    prompt: formData.get("prompt"),
    platform: formData.get("platform") || undefined,
  });
  if (!parsed.success) return { error: "Please describe your app.", fieldErrors: fieldErrors(parsed.error) };

  const supabase = await createClient();
  const { data, error } = await supabase
    .from("projects")
    .insert({
      owner_id: user.id,
      name: projectNameFromPrompt(parsed.data.prompt),
      prompt: parsed.data.prompt,
      description: parsed.data.prompt.slice(0, 280),
      platform: parsed.data.platform,
      status: "draft",
    })
    .select("id")
    .single();
  if (error || !data) return { error: friendlyDbError(error) };

  revalidatePath("/dashboard");
  revalidatePath("/projects");
  redirect(`/projects/${data.id}`);
}

export async function renameProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const parsed = renameProjectSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Invalid name.", fieldErrors: fieldErrors(parsed.error) };
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("projects")
    .update({ name: parsed.data.name })
    .eq("id", parsed.data.id)
    .select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Project not found." };
  revalidatePath("/projects", "layout");
  return { ok: true, message: "Project renamed." };
}

async function setArchived(formData: FormData, archived: boolean): Promise<ActionState> {
  await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Invalid project." };
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("projects")
    .update({ status: archived ? "archived" : "draft" })
    .eq("id", parsed.data.id)
    .select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Project not found." };
  revalidatePath("/projects", "layout");
  revalidatePath("/dashboard");
  return { ok: true };
}

export async function archiveProject(_prev: ActionState, formData: FormData) {
  return setArchived(formData, true);
}

export async function unarchiveProject(_prev: ActionState, formData: FormData) {
  return setArchived(formData, false);
}

export async function duplicateProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Invalid project." };
  const supabase = await createClient();

  const { data: source, error: srcErr } = await supabase.from("projects").select("*").eq("id", parsed.data.id).maybeSingle();
  if (srcErr) return { error: friendlyDbError(srcErr) };
  if (!source) return { error: "Project not found." };

  const { data: copy, error } = await supabase
    .from("projects")
    .insert({
      owner_id: user.id,
      name: `${source.name} (copy)`.slice(0, 80),
      description: source.description,
      prompt: source.prompt,
      platform: source.platform,
      template_id: source.template_id,
      status: "draft",
    })
    .select("id")
    .single();
  if (error || !copy) return { error: friendlyDbError(error) };

  const { data: files, error: filesErr } = await supabase
    .from("project_files")
    .select("path, content")
    .eq("project_id", source.id);
  if (filesErr) return { error: friendlyDbError(filesErr) };
  if (files.length) {
    const { error: insErr } = await supabase
      .from("project_files")
      .insert(files.map((f) => ({ project_id: copy.id, path: f.path, content: f.content })));
    if (insErr) return { error: friendlyDbError(insErr) };
  }

  revalidatePath("/projects", "layout");
  revalidatePath("/dashboard");
  return { ok: true, message: "Project duplicated." };
}

export async function deleteProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Invalid project." };
  if (formData.get("confirm") !== "delete") return { error: "Confirmation required." };
  const supabase = await createClient();
  const { data, error } = await supabase.from("projects").delete().eq("id", parsed.data.id).select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Project not found." };
  revalidatePath("/projects", "layout");
  revalidatePath("/dashboard");
  if (formData.get("redirect") === "list") redirect("/projects");
  return { ok: true };
}

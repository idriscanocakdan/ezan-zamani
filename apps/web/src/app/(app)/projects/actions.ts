"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { requireUser } from "@/lib/data";
import { friendlyDbError } from "@/lib/errors";
import { type ActionState, fieldErrors, projectIdSchema, renameProjectSchema } from "@/lib/validation";

function refresh() {
  revalidatePath("/projects", "layout");
  revalidatePath("/dashboard");
}

export async function renameProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const parsed = renameProjectSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Geçersiz ad.", fieldErrors: fieldErrors(parsed.error) };
  const supabase = await createClient();
  const { data, error } = await supabase.from("projects").update({ name: parsed.data.name }).eq("id", parsed.data.id).select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Uygulama bulunamadı." };
  refresh();
  return { ok: true, message: "Ad değiştirildi." };
}

async function setArchived(formData: FormData, archived: boolean): Promise<ActionState> {
  await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Geçersiz uygulama." };
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("projects")
    .update({ archived_at: archived ? new Date().toISOString() : null })
    .eq("id", parsed.data.id)
    .select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Uygulama bulunamadı." };
  refresh();
  return { ok: true };
}

export async function archiveProject(_prev: ActionState, formData: FormData) {
  return setArchived(formData, true);
}

export async function unarchiveProject(_prev: ActionState, formData: FormData) {
  return setArchived(formData, false);
}

/** Duplicate = same idea and current source files, as a fresh project at the idea stage. */
export async function duplicateProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const user = await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Geçersiz uygulama." };
  const supabase = await createClient();

  const { data: source, error: srcErr } = await supabase.from("projects").select("*").eq("id", parsed.data.id).maybeSingle();
  if (srcErr) return { error: friendlyDbError(srcErr) };
  if (!source) return { error: "Uygulama bulunamadı." };

  const { data: copy, error } = await supabase
    .from("projects")
    .insert({
      owner_id: user.id,
      name: `${source.name} (kopya)`.slice(0, 80),
      description: source.description,
      prompt: source.prompt,
      platform: source.platform,
      template_id: source.template_id,
    })
    .select("id")
    .single();
  if (error || !copy) return { error: friendlyDbError(error) };

  const { data: files, error: filesErr } = await supabase.from("project_files").select("path, content").eq("project_id", source.id);
  if (filesErr) return { error: friendlyDbError(filesErr) };
  if (files.length) {
    const { error: insErr } = await supabase
      .from("project_files")
      .insert(files.map((f) => ({ project_id: copy.id, path: f.path, content: f.content })));
    if (insErr) return { error: friendlyDbError(insErr) };
  }
  refresh();
  return { ok: true, message: "Kopya oluşturuldu." };
}

export async function deleteProject(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const parsed = projectIdSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Geçersiz uygulama." };
  if (formData.get("confirm") !== "delete") return { error: "Onay gerekli." };
  const supabase = await createClient();
  const { data, error } = await supabase.from("projects").delete().eq("id", parsed.data.id).select("id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Uygulama bulunamadı." };
  refresh();
  if (formData.get("redirect") === "list") redirect("/projects");
  return { ok: true };
}

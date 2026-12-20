"use server";

import { revalidatePath } from "next/cache";
import { z } from "zod";
import { createClient } from "@/lib/supabase/server";
import { createAdminClient } from "@/lib/supabase/admin";
import { requireUser } from "@/lib/data";
import { friendlyDbError } from "@/lib/errors";
import { readImageInfo } from "@/lib/image-size";
import { appIdentitySchema, storeListingSchema, validateAsset } from "@/lib/store-rules";
import { type ActionState, fieldErrors } from "@/lib/validation";
import type { Database } from "@/lib/database.types";

type ConfigUpdate = Database["public"]["Tables"]["app_configs"]["Update"];

const BUCKET = "project-assets";
const MAX_SCREENSHOTS = 8; // Google Play's per-device limit (Apple allows 10)
const projectIdField = z.object({ projectId: z.uuid() });

async function updateConfig(projectId: string, values: ConfigUpdate): Promise<ActionState> {
  const supabase = await createClient();
  const { data, error } = await supabase.from("app_configs").update(values).eq("project_id", projectId).select("project_id");
  if (error) return { error: friendlyDbError(error) };
  if (!data?.length) return { error: "Uygulama bulunamadı." };
  revalidatePath(`/projects/${projectId}/publish`);
  return { ok: true, message: "Kaydedildi." };
}

export async function updateAppIdentity(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const id = projectIdField.safeParse({ projectId: formData.get("projectId") });
  const parsed = appIdentitySchema.safeParse(Object.fromEntries(formData));
  if (!id.success) return { error: "Geçersiz uygulama." };
  if (!parsed.success) return { error: "Lütfen işaretli alanları düzelt.", fieldErrors: fieldErrors(parsed.error) };
  return updateConfig(id.data.projectId, parsed.data);
}

export async function updateStoreListing(_prev: ActionState, formData: FormData): Promise<ActionState> {
  await requireUser();
  const id = projectIdField.safeParse({ projectId: formData.get("projectId") });
  const parsed = storeListingSchema.safeParse(Object.fromEntries(formData));
  if (!id.success) return { error: "Geçersiz uygulama." };
  if (!parsed.success) return { error: "Lütfen işaretli alanları düzelt.", fieldErrors: fieldErrors(parsed.error) };
  return updateConfig(id.data.projectId, parsed.data);
}

const registerSchema = z.object({
  projectId: z.uuid(),
  kind: z.enum(["icon", "phone_screenshot"]),
  path: z.string().max(512),
});

/**
 * Called after the browser uploaded a file to the user's own storage folder.
 * The server re-reads the file and checks the real image header — the client's
 * word about type or size is never trusted. Only then is the asset recorded.
 */
export async function registerStoreAsset(input: z.infer<typeof registerSchema>): Promise<ActionState> {
  const user = await requireUser();
  const parsed = registerSchema.safeParse(input);
  if (!parsed.success) return { error: "Geçersiz istek." };
  const { projectId, kind, path } = parsed.data;

  const expected = new RegExp(`^${user.id}/${projectId}/store/[0-9a-f-]{36}\\.(png|jpe?g)$`);
  if (!expected.test(path)) return { error: "Geçersiz dosya yolu." };

  const supabase = await createClient();
  const { data: project } = await supabase.from("projects").select("id").eq("id", projectId).maybeSingle();
  if (!project) return { error: "Uygulama bulunamadı." };

  const admin = createAdminClient();
  const discard = () => supabase.storage.from(BUCKET).remove([path]);

  const { data: blob, error: dlErr } = await supabase.storage.from(BUCKET).download(path);
  if (dlErr || !blob) return { error: "Yüklenen dosya okunamadı." };
  const info = readImageInfo(new Uint8Array(await blob.arrayBuffer()));
  if (!info) {
    await discard();
    return { error: "Dosya geçerli bir PNG veya JPEG görseli değil." };
  }
  const check = validateAsset(kind, info.type, info.width, info.height);
  if (!check.ok) {
    await discard();
    return { error: check.error };
  }

  const { data: existing } = await supabase.from("store_assets").select("id, storage_path").eq("project_id", projectId).eq("kind", kind);
  if (kind === "phone_screenshot" && (existing?.length ?? 0) >= MAX_SCREENSHOTS) {
    await discard();
    return { error: `En fazla ${MAX_SCREENSHOTS} ekran görüntüsü yükleyebilirsin.` };
  }

  const { error: insErr } = await admin.from("store_assets").insert({
    project_id: projectId,
    kind,
    storage_path: path,
    width: info.width,
    height: info.height,
    content_type: info.type,
  });
  if (insErr) {
    await discard();
    return { error: friendlyDbError(insErr) };
  }

  // A project has exactly one icon: replace the previous one.
  if (kind === "icon" && existing?.length) {
    await admin.from("store_assets").delete().in("id", existing.map((e) => e.id));
    await supabase.storage.from(BUCKET).remove(existing.map((e) => e.storage_path));
  }

  await admin.from("audit_logs").insert({
    actor_id: user.id, action: "store_asset.add", target_type: "project", target_id: projectId,
    metadata: { kind, width: info.width, height: info.height },
  });
  revalidatePath(`/projects/${projectId}/publish`);
  return { ok: true };
}

export async function deleteStoreAsset(formData: FormData): Promise<void> {
  await requireUser();
  const parsed = z.object({ id: z.uuid(), projectId: z.uuid() }).safeParse(Object.fromEntries(formData));
  if (!parsed.success) return;
  const supabase = await createClient();
  const { data } = await supabase.from("store_assets").delete().eq("id", parsed.data.id).select("storage_path");
  if (data?.length) await supabase.storage.from(BUCKET).remove(data.map((d) => d.storage_path));
  revalidatePath(`/projects/${parsed.data.projectId}/publish`);
}

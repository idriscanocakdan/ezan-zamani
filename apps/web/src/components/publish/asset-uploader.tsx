"use client";

import { useRef, useState, useTransition } from "react";
import { useRouter } from "next/navigation";
import { ImagePlus, Loader2 } from "lucide-react";
import { createClient } from "@/lib/supabase/client";
import { registerStoreAsset } from "@/app/(app)/projects/[id]/publish/actions";
import { cn } from "@/lib/utils";

/**
 * Uploads straight into the user's own storage folder (enforced by storage RLS),
 * then asks the server to verify the image and record it.
 */
export function AssetUploader({
  projectId, userId, kind, label, className,
}: { projectId: string; userId: string; kind: "icon" | "phone_screenshot"; label: string; className?: string }) {
  const input = useRef<HTMLInputElement>(null);
  const [error, setError] = useState<string | null>(null);
  const [busy, startTransition] = useTransition();
  const [uploading, setUploading] = useState(false);
  const router = useRouter();

  async function onFile(file: File) {
    setError(null);
    if (!["image/png", "image/jpeg"].includes(file.type)) return setError("Yalnızca PNG veya JPEG yükleyebilirsin.");
    if (file.size > 10 * 1024 * 1024) return setError("Dosya en fazla 10 MB olabilir.");
    setUploading(true);
    const ext = file.type === "image/png" ? "png" : "jpg";
    const path = `${userId}/${projectId}/store/${crypto.randomUUID()}.${ext}`;
    const { error: upErr } = await createClient().storage.from("project-assets").upload(path, file, { contentType: file.type });
    setUploading(false);
    if (upErr) return setError("Yükleme başarısız oldu. Tekrar dene.");
    startTransition(async () => {
      const res = await registerStoreAsset({ projectId, kind, path });
      if (res.error) setError(res.error);
      else router.refresh();
    });
  }

  const pending = uploading || busy;
  return (
    <div className={className}>
      <input
        ref={input}
        type="file"
        accept="image/png,image/jpeg"
        className="sr-only"
        aria-label={label}
        data-testid={`upload-${kind}`}
        onChange={(e) => {
          const f = e.target.files?.[0];
          if (f) void onFile(f);
          e.target.value = "";
        }}
      />
      <button
        type="button"
        disabled={pending}
        onClick={() => input.current?.click()}
        className={cn(
          "flex h-full min-h-28 w-full flex-col items-center justify-center gap-1.5 rounded-xl border border-dashed border-border-strong p-3 text-xs text-fg-muted transition-colors hover:border-accent hover:text-fg disabled:opacity-60",
        )}
      >
        {pending ? <Loader2 className="h-5 w-5 animate-spin" /> : <ImagePlus className="h-5 w-5" />}
        {pending ? "Kontrol ediliyor…" : label}
      </button>
      {error && <p className="mt-1.5 text-xs text-danger" role="alert">{error}</p>}
    </div>
  );
}

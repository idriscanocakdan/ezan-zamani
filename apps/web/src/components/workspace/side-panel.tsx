"use client";

import { useState } from "react";
import { FileCode2, History, Monitor, Smartphone } from "lucide-react";
import { cn, timeAgo } from "@/lib/utils";

type FileRow = { path: string; size_bytes: number | null; updated_at: string };
type VersionRow = { id: string; version: number; message: string; created_at: string };

const TABS = [
  { key: "preview", label: "Önizleme", Icon: Monitor },
  { key: "code", label: "Kod", Icon: FileCode2 },
  { key: "versions", label: "Sürümler", Icon: History },
] as const;

/** Real artefacts of the project. Code is always available — but secondary to the conversation. */
export function SidePanel({ files, versions, previewUrl }: { files: FileRow[]; versions: VersionRow[]; previewUrl: string | null }) {
  const [tab, setTab] = useState<(typeof TABS)[number]["key"]>("preview");
  const [device, setDevice] = useState<"desktop" | "phone">("phone");

  return (
    <div className="flex h-full flex-col">
      <div role="tablist" aria-label="Proje paneli" className="flex gap-1 border-b border-border p-2">
        {TABS.map(({ key, label, Icon }) => (
          <button
            key={key}
            role="tab"
            aria-selected={tab === key}
            onClick={() => setTab(key)}
            className={cn(
              "inline-flex items-center gap-1.5 rounded-lg px-3 py-1.5 text-sm font-medium",
              tab === key ? "bg-bg-subtle text-fg" : "text-fg-muted hover:text-fg",
            )}
          >
            <Icon className="h-4 w-4" /> {label}
            {key === "code" && files.length > 0 && <span className="text-xs text-fg-subtle">{files.length}</span>}
          </button>
        ))}
      </div>

      <div className="flex-1 overflow-y-auto p-4" role="tabpanel">
        {tab === "preview" && (
          <div className="flex h-full flex-col gap-3">
            <div className="flex items-center justify-between">
              <div className="inline-flex rounded-lg bg-bg-subtle p-0.5" role="radiogroup" aria-label="Cihaz">
                {([["phone", Smartphone, "Telefon"], ["desktop", Monitor, "Masaüstü"]] as const).map(([d, Icon, label]) => (
                  <button key={d} role="radio" aria-checked={device === d} aria-label={label} onClick={() => setDevice(d)}
                    className={cn("flex h-7 w-8 items-center justify-center rounded-md", device === d ? "bg-bg-elevated shadow-sm" : "text-fg-subtle")}>
                    <Icon className="h-3.5 w-3.5" />
                  </button>
                ))}
              </div>
              {previewUrl && (
                <a href={previewUrl} target="_blank" rel="noopener noreferrer" className="text-xs font-medium text-accent hover:underline">Yeni sekmede aç</a>
              )}
            </div>
            <div className={cn("mx-auto flex w-full flex-1 items-center justify-center rounded-2xl border border-dashed border-border-strong bg-bg-subtle",
              device === "phone" ? "max-w-[300px] min-h-[520px] rounded-[2rem]" : "min-h-[360px]")}>
              {previewUrl ? (
                <iframe src={previewUrl} title="Uygulama önizlemesi" sandbox="allow-scripts allow-forms allow-same-origin" className="h-full w-full rounded-[inherit]" />
              ) : (
                <p className="max-w-[14rem] px-4 text-center text-sm text-fg-muted" data-testid="preview-empty">
                  Uygulaman geliştirilip doğrulandığında burada canlı çalışacak.
                </p>
              )}
            </div>
          </div>
        )}

        {tab === "code" && (
          files.length === 0 ? (
            <p className="text-sm text-fg-muted">Henüz kaynak kod yok. Kod, GELİŞTİRME aşamasında oluşturulur ve burada listelenir.</p>
          ) : (
            <ul className="divide-y divide-border text-sm">
              {files.map((f) => (
                <li key={f.path} className="flex justify-between gap-3 py-2 font-mono text-xs">
                  <span className="truncate">{f.path}</span>
                  <span className="shrink-0 text-fg-subtle">{Math.ceil((f.size_bytes ?? 0) / 1024)} KB</span>
                </li>
              ))}
            </ul>
          )
        )}

        {tab === "versions" && (
          versions.length === 0 ? (
            <p className="text-sm text-fg-muted">Henüz sürüm yok. NOVA&apos;nın yaptığı her değişiklik bir sürüm olarak kaydedilir; istediğin sürüme geri dönebilirsin.</p>
          ) : (
            <ol className="space-y-2">
              {versions.map((v) => (
                <li key={v.id} className="rounded-xl border border-border p-3 text-sm">
                  <p className="font-medium">Sürüm {v.version}</p>
                  <p className="text-fg-muted">{v.message || "—"}</p>
                  <p className="text-xs text-fg-subtle">{timeAgo(v.created_at)}</p>
                </li>
              ))}
            </ol>
          )
        )}
      </div>
    </div>
  );
}

"use client";

import { useActionState, useEffect, useRef, useState } from "react";
import { Archive, ArchiveRestore, Copy, MoreHorizontal, Pencil, Trash2 } from "lucide-react";
import {
  archiveProject,
  deleteProject,
  duplicateProject,
  renameProject,
  unarchiveProject,
} from "@/app/(app)/projects/actions";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { SubmitButton } from "@/components/ui/submit-button";
import type { ActionState } from "@/lib/validation";
import { cn } from "@/lib/utils";

type Mode = "menu" | "rename" | "delete" | null;

function MenuItem({ children, danger, ...props }: React.ButtonHTMLAttributes<HTMLButtonElement> & { danger?: boolean }) {
  return (
    <button
      type="submit"
      role="menuitem"
      className={cn(
        "flex w-full items-center gap-2.5 rounded-lg px-2.5 py-2 text-left text-sm hover:bg-bg-subtle",
        danger ? "text-danger" : "text-fg",
      )}
      {...props}
    >
      {children}
    </button>
  );
}

export function ProjectActions({
  project,
  redirectAfterDelete,
}: {
  project: { id: string; name: string; archived_at: string | null };
  redirectAfterDelete?: boolean;
}) {
  const [mode, setMode] = useState<Mode>(null);
  const ref = useRef<HTMLDivElement>(null);
  const [renameState, renameAction] = useActionState<ActionState, FormData>(renameProject, {});
  const [dupState, dupAction] = useActionState<ActionState, FormData>(duplicateProject, {});
  const [archState, archAction] = useActionState<ActionState, FormData>(
    project.archived_at ? unarchiveProject : archiveProject,
    {},
  );
  const [delState, delAction] = useActionState<ActionState, FormData>(deleteProject, {});
  const error = renameState.error || dupState.error || archState.error || delState.error;

  // Close after successful mutations.
  useEffect(() => {
    if (renameState.ok || dupState.ok || archState.ok) setMode(null);
  }, [renameState, dupState, archState]);

  useEffect(() => {
    if (!mode) return;
    const onDown = (e: MouseEvent) => {
      if (ref.current && !ref.current.contains(e.target as Node)) setMode(null);
    };
    const onKey = (e: KeyboardEvent) => e.key === "Escape" && setMode(null);
    document.addEventListener("mousedown", onDown);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("mousedown", onDown);
      document.removeEventListener("keydown", onKey);
    };
  }, [mode]);

  return (
    <div ref={ref} className="relative">
      <button
        type="button"
        aria-label={`${project.name} için işlemler`}
        aria-haspopup="menu"
        aria-expanded={mode !== null}
        onClick={() => setMode(mode ? null : "menu")}
        className="flex h-8 w-8 items-center justify-center rounded-lg text-fg-muted hover:bg-bg-subtle hover:text-fg"
      >
        <MoreHorizontal className="h-4 w-4" />
      </button>

      {mode && (
        <div className="absolute right-0 top-9 z-20 w-64 rounded-xl border border-border bg-bg-elevated p-1.5 shadow-2xl" role="menu">
          {mode === "menu" && (
            <>
              <MenuItem type="button" onClick={() => setMode("rename")}>
                <Pencil className="h-4 w-4" /> Yeniden adlandır
              </MenuItem>
              <form action={dupAction}>
                <input type="hidden" name="id" value={project.id} />
                <MenuItem>
                  <Copy className="h-4 w-4" /> Kopyasını oluştur
                </MenuItem>
              </form>
              <form action={archAction}>
                <input type="hidden" name="id" value={project.id} />
                {project.archived_at ? (
                  <MenuItem>
                    <ArchiveRestore className="h-4 w-4" /> Arşivden çıkar
                  </MenuItem>
                ) : (
                  <MenuItem>
                    <Archive className="h-4 w-4" /> Arşivle
                  </MenuItem>
                )}
              </form>
              <MenuItem type="button" danger onClick={() => setMode("delete")}>
                <Trash2 className="h-4 w-4" /> Sil
              </MenuItem>
            </>
          )}

          {mode === "rename" && (
            <form action={renameAction} className="space-y-2 p-1.5">
              <input type="hidden" name="id" value={project.id} />
              <label htmlFor={`rename-${project.id}`} className="text-xs font-medium text-fg-muted">Uygulama adı</label>
              <Input id={`rename-${project.id}`} name="name" defaultValue={project.name} maxLength={80} autoFocus className="h-9" />
              <div className="flex justify-end gap-2">
                <Button type="button" variant="ghost" size="sm" onClick={() => setMode(null)}>Vazgeç</Button>
                <SubmitButton size="sm">Kaydet</SubmitButton>
              </div>
            </form>
          )}

          {mode === "delete" && (
            <form action={delAction} className="space-y-2 p-1.5">
              <input type="hidden" name="id" value={project.id} />
              <input type="hidden" name="confirm" value="delete" />
              {redirectAfterDelete && <input type="hidden" name="redirect" value="list" />}
              <p className="text-sm">
                <strong>{project.name}</strong> silinsin mi? Kodu, veritabanı kayıtları ve tüm sürümleri kalıcı olarak silinir.
              </p>
              <div className="flex justify-end gap-2">
                <Button type="button" variant="ghost" size="sm" onClick={() => setMode(null)}>Vazgeç</Button>
                <SubmitButton size="sm" variant="danger">Kalıcı olarak sil</SubmitButton>
              </div>
            </form>
          )}
          {error && <p className="px-2.5 pb-1.5 text-xs text-danger" role="alert">{error}</p>}
        </div>
      )}
    </div>
  );
}

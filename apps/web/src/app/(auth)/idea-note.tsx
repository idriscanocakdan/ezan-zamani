import { Sparkles } from "lucide-react";

/** Reassures the visitor that the idea they typed is kept and will be built right after sign-in. */
export function IdeaNote({ idea }: { idea: string }) {
  return (
    <div className="rounded-2xl border border-accent/30 bg-accent-soft p-4" data-testid="pending-idea">
      <p className="flex items-center gap-2 text-xs font-semibold text-accent">
        <Sparkles className="h-3.5 w-3.5" /> Fikrin kaydedildi — girişten hemen sonra oluşturmaya başlıyoruz
      </p>
      <p className="mt-1.5 line-clamp-3 text-sm text-fg">“{idea}”</p>
    </div>
  );
}

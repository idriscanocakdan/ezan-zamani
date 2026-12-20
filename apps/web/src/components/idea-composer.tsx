"use client";

import { useActionState, useRef, useState } from "react";
import { Sparkles } from "lucide-react";
import { submitIdea } from "@/app/_actions/idea";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import { IDEA_MAX, IDEA_MIN, type ActionState } from "@/lib/validation";

export const IDEA_SUGGESTIONS = [
  "Emlakçıların ilan girdiği, alıcıların randevu alabildiği bir emlak uygulaması",
  "Seri ve hatırlatıcılı bir alışkanlık takip uygulaması",
  "Menüsü, rezervasyonu ve online siparişi olan bir restoran uygulaması",
  "Müşteri, teklif ve takip görüşmelerini yöneten bir CRM",
];

/** The product's one primary action: describe the app, press the button. Nothing technical is asked. */
export function IdeaComposer({ autoFocus, suggestions = true }: { autoFocus?: boolean; suggestions?: boolean }) {
  const [state, action] = useActionState<ActionState, FormData>(submitIdea, {});
  const [idea, setIdea] = useState("");
  const formRef = useRef<HTMLFormElement>(null);
  const tooShort = idea.trim().length < IDEA_MIN;

  return (
    <div className="space-y-3">
      <form
        ref={formRef}
        action={action}
        className="rounded-3xl border border-border bg-bg-elevated p-3 shadow-card transition-colors focus-within:border-accent/60"
      >
        <label htmlFor="idea" className="sr-only">Uygulama fikrin</label>
        <textarea
          id="idea"
          name="idea"
          value={idea}
          onChange={(e) => setIdea(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === "Enter" && (e.metaKey || e.ctrlKey) && !tooShort) formRef.current?.requestSubmit();
          }}
          autoFocus={autoFocus}
          maxLength={IDEA_MAX}
          rows={5}
          placeholder="Uygulama fikrini anlat… Örneğin: “Kuaförlerin randevularını yönettiği, müşterilerin telefondan randevu alabildiği bir uygulama.”"
          aria-invalid={!!state.fieldErrors?.idea}
          aria-describedby="idea-help"
          className="w-full resize-none bg-transparent px-3 py-2.5 text-base leading-relaxed text-fg placeholder:text-fg-subtle focus:outline-none focus-visible:shadow-none sm:text-lg"
        />
        <div className="flex flex-col gap-3 px-1 pb-1 sm:flex-row sm:items-center sm:justify-between">
          <p id="idea-help" className="px-2 text-xs text-fg-subtle">
            Teknik bilgi gerekmez. Gerekirse NOVA sana birkaç kısa soru sorar.
          </p>
          <SubmitButton size="lg" className="w-full shrink-0 whitespace-nowrap rounded-2xl sm:w-auto" disabled={tooShort} pendingText="Hazırlanıyor…">
            <Sparkles className="h-4 w-4" /> Hayalindeki uygulamayı oluştur
          </SubmitButton>
        </div>
      </form>
      {state.error && <Alert>{state.fieldErrors?.idea?.[0] ?? state.error}</Alert>}
      {suggestions && (
        <div className="flex flex-wrap gap-2" aria-label="Fikir önerileri">
          {IDEA_SUGGESTIONS.map((s) => (
            <button
              key={s}
              type="button"
              onClick={() => setIdea(s)}
              className="rounded-full border border-border bg-bg-elevated px-3 py-1.5 text-left text-xs text-fg-muted transition-colors hover:border-border-strong hover:text-fg"
            >
              {s}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

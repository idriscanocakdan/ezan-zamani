import { Bot, Info } from "lucide-react";
import type { Message, ProjectPlan } from "@/lib/data";
import { Avatar } from "@/components/app/avatar";
import { timeAgo } from "@/lib/utils";
import { PlanCard } from "./plan-card";

export function Conversation({
  messages,
  plan,
  userName,
  engine,
}: {
  messages: Message[];
  plan: ProjectPlan | null;
  userName: string;
  engine: { ready: boolean; providers: string[] };
}) {
  return (
    <div className="flex h-full flex-col">
      <div className="flex-1 space-y-5 overflow-y-auto p-4 sm:p-5" data-testid="conversation">
        {messages.map((m) =>
          m.role === "user" ? (
            <div key={m.id} className="flex justify-end gap-2.5" data-testid="message-user">
              <div className="max-w-[85%] rounded-2xl rounded-tr-md bg-accent px-4 py-2.5 text-sm text-accent-fg">
                <p className="whitespace-pre-wrap">{m.content}</p>
                <p className="mt-1 text-[11px] opacity-70">{timeAgo(m.created_at)}</p>
              </div>
              <Avatar name={userName} url={null} className="h-8 w-8" />
            </div>
          ) : (
            <div key={m.id} className="flex gap-2.5" data-testid="message-assistant">
              <span className="nova-gradient flex h-8 w-8 shrink-0 items-center justify-center rounded-full text-white">
                <Bot className="h-4 w-4" />
              </span>
              <div className="max-w-[85%] rounded-2xl rounded-tl-md bg-bg-subtle px-4 py-2.5 text-sm">
                <p className="whitespace-pre-wrap">{m.content}</p>
              </div>
            </div>
          ),
        )}

        {plan && <PlanCard plan={plan} />}

        {!engine.ready && !plan && (
          <div className="flex gap-2.5 rounded-2xl border border-border bg-bg-elevated p-4 text-sm" role="status" data-testid="engine-status">
            <Info className="mt-0.5 h-4 w-4 shrink-0 text-accent" />
            <div className="space-y-1.5">
              <p className="font-medium">Fikrin kaydedildi. Planlama henüz başlamadı.</p>
              <p className="text-fg-muted">
                NOVA&apos;nın planlama motoru bu ortamda henüz etkin değil. Etkinleştiğinde PLAN aşaması bu
                konuşmada otomatik olarak başlayacak; sana en fazla birkaç kısa soru soracak.
              </p>
              <details className="text-xs text-fg-subtle">
                <summary className="cursor-pointer">Teknik ayrıntı</summary>
                <p className="mt-1">
                  AI sağlayıcıları: {engine.providers.length ? engine.providers.join(", ") + " anahtarı tanımlı" : "tanımlı anahtar yok (ANTHROPIC_API_KEY / OPENAI_API_KEY)"}.
                  Planlama ajanı yol haritasının sıradaki adımıdır.
                </p>
              </details>
            </div>
          </div>
        )}
      </div>

      <form className="border-t border-border p-3" aria-label="NOVA'ya mesaj gönder">
        <div className="flex items-end gap-2 rounded-2xl border border-border bg-bg-subtle p-2 opacity-70">
          <label htmlFor="chat" className="sr-only">Mesajın</label>
          <textarea
            id="chat"
            rows={1}
            disabled
            placeholder={engine.ready ? "Değişiklik iste… (örn. “Tasarımı koyu yap”)" : "AI motoru henüz etkin değil"}
            className="flex-1 resize-none bg-transparent px-2 py-1.5 text-sm placeholder:text-fg-subtle focus:outline-none"
          />
          <button type="submit" disabled className="h-9 rounded-xl bg-accent px-4 text-sm font-medium text-accent-fg disabled:opacity-50">
            Gönder
          </button>
        </div>
      </form>
    </div>
  );
}

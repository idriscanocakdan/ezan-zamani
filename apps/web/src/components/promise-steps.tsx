import { ArrowRight, PencilLine, Rocket, Smartphone } from "lucide-react";
import { cn } from "@/lib/utils";

const STEPS = [
  { Icon: PencilLine, title: "Fikrini yaz", body: "Ne istediğini kendi cümlelerinle anlat." },
  { Icon: Smartphone, title: "Uygulaman hazır olsun", body: "NOVA planlar, kodlar, çalıştırır, test eder." },
  { Icon: Rocket, title: "Yayınla", body: "App Store ve Google Play'e gönder." },
];

export function PromiseSteps({ className, layout = "vertical" }: { className?: string; layout?: "vertical" | "horizontal" }) {
  return (
    <ol className={cn(layout === "horizontal" ? "grid gap-3 sm:grid-cols-3" : "space-y-5", className)}>
      {STEPS.map(({ Icon, title, body }, i) => (
        <li key={title} className={cn("flex items-start gap-3", layout === "horizontal" && "relative rounded-2xl border border-border bg-bg-elevated p-4 shadow-card")}>
          <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-xl bg-accent-soft text-accent">
            <Icon className="h-5 w-5" />
          </span>
          <div>
            <p className="font-semibold">
              <span className="text-fg-subtle">{i + 1}.</span> {title}
            </p>
            <p className="text-sm text-fg-muted">{body}</p>
          </div>
          {layout === "horizontal" && i < STEPS.length - 1 && (
            <ArrowRight className="absolute -right-3 top-1/2 hidden h-5 w-5 -translate-y-1/2 rounded-full bg-bg text-fg-subtle sm:block" aria-hidden />
          )}
        </li>
      ))}
    </ol>
  );
}

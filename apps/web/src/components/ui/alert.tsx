import { cn } from "@/lib/utils";

export function Alert({
  tone = "danger",
  className,
  ...props
}: React.HTMLAttributes<HTMLDivElement> & { tone?: "danger" | "success" | "info" }) {
  const tones = {
    danger: "border-danger/30 bg-danger/8 text-danger",
    success: "border-success/30 bg-success/8 text-success",
    info: "border-accent/30 bg-accent-soft text-fg",
  };
  return <div role={tone === "danger" ? "alert" : "status"} className={cn("rounded-xl border px-4 py-3 text-sm", tones[tone], className)} {...props} />;
}

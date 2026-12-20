import { cn } from "@/lib/utils";

export function initials(name: string) {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (!parts.length) return "?";
  return ((parts[0][0] ?? "") + (parts.length > 1 ? parts[parts.length - 1][0] : "")).toUpperCase();
}

export function Avatar({ name, url, className }: { name: string; url: string | null; className?: string }) {
  if (url) {
    // eslint-disable-next-line @next/next/no-img-element
    return <img src={url} alt="" referrerPolicy="no-referrer" className={cn("h-9 w-9 rounded-full object-cover", className)} />;
  }
  return (
    <span
      aria-hidden
      className={cn("nova-gradient flex h-9 w-9 shrink-0 items-center justify-center rounded-full text-xs font-semibold text-white", className)}
    >
      {initials(name)}
    </span>
  );
}

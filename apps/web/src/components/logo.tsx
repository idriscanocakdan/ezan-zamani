import { cn } from "@/lib/utils";

/**
 * NOVA mark: a four-point "nova burst" on a gradient tile.
 * The tile is CSS (not an SVG gradient) so multiple logos on one page never
 * collide on a shared SVG `id` — e.g. when the desktop sidebar is hidden.
 */
export function LogoMark({ className }: { className?: string }) {
  return (
    <span className={cn("nova-gradient inline-flex h-8 w-8 shrink-0 items-center justify-center rounded-[9px]", className)} aria-hidden>
      <svg viewBox="0 0 32 32" className="h-full w-full">
        <path
          d="M16 5.5c.6 5.2 2.3 8 5.1 9.4 1.2.6 2.7.9 4.4 1.1-5.2.6-8 2.3-9.4 5.1-.6 1.2-.9 2.7-1.1 4.4-.6-5.2-2.3-8-5.1-9.4-1.2-.6-2.7-.9-4.4-1.1 5.2-.6 8-2.3 9.4-5.1.6-1.2.9-2.7 1.1-4.4Z"
          fill="#fff"
        />
      </svg>
    </span>
  );
}

export function Logo({ className }: { className?: string }) {
  return (
    <span className={cn("inline-flex items-center gap-2.5", className)}>
      <LogoMark />
      <span className="font-display text-lg font-semibold tracking-tight">
        NOVA<span className="text-fg-subtle font-medium"> AI</span>
      </span>
    </span>
  );
}

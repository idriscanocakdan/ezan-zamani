import { signInWithProvider } from "./actions";
import { publicEnv } from "@/lib/env";
import { buttonClasses } from "@/components/ui/button";

function GoogleIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4" aria-hidden>
      <path fill="#EA4335" d="M12 10.2v3.9h5.5c-.2 1.3-1.6 3.8-5.5 3.8-3.3 0-6-2.7-6-6.1s2.7-6.1 6-6.1c1.9 0 3.1.8 3.8 1.5l2.6-2.5C16.8 3.2 14.6 2.2 12 2.2 6.6 2.2 2.2 6.6 2.2 12s4.4 9.8 9.8 9.8c5.7 0 9.4-4 9.4-9.6 0-.6-.1-1.1-.2-1.6H12Z" />
    </svg>
  );
}

function AppleIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-4 w-4 fill-current" aria-hidden>
      <path d="M16.4 12.6c0-2.6 2.1-3.8 2.2-3.9-1.2-1.8-3.1-2-3.7-2-1.6-.2-3.1.9-3.9.9-.8 0-2-.9-3.4-.9-1.7 0-3.3 1-4.2 2.6-1.8 3.1-.5 7.7 1.3 10.2.9 1.2 1.9 2.6 3.2 2.6 1.3-.1 1.8-.8 3.3-.8s2 .8 3.4.8c1.4 0 2.3-1.3 3.1-2.5 1-1.4 1.4-2.8 1.4-2.9 0 0-2.7-1-2.7-4.1ZM13.9 5c.7-.9 1.2-2 1-3.2-1 0-2.3.7-3 1.6-.7.8-1.2 2-1.1 3.1 1.2.1 2.3-.6 3.1-1.5Z" />
    </svg>
  );
}

export function OAuthButtons({ next }: { next?: string }) {
  const env = publicEnv();
  const providers = [
    env.NEXT_PUBLIC_AUTH_GOOGLE_ENABLED === "true" && { id: "google", label: "Continue with Google", Icon: GoogleIcon },
    env.NEXT_PUBLIC_AUTH_APPLE_ENABLED === "true" && { id: "apple", label: "Continue with Apple", Icon: AppleIcon },
  ].filter(Boolean) as { id: string; label: string; Icon: () => React.JSX.Element }[];

  if (providers.length === 0) return null;
  return (
    <div className="space-y-3">
      {providers.map(({ id, label, Icon }) => (
        <form key={id} action={signInWithProvider}>
          <input type="hidden" name="provider" value={id} />
          <input type="hidden" name="next" value={next ?? "/dashboard"} />
          <button type="submit" className={buttonClasses("outline", "lg", "w-full")}>
            <Icon />
            {label}
          </button>
        </form>
      ))}
      <div className="flex items-center gap-3 py-2 text-xs text-fg-subtle">
        <span className="h-px flex-1 bg-border" /> or <span className="h-px flex-1 bg-border" />
      </div>
    </div>
  );
}

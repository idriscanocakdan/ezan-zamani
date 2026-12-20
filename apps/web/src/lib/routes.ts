/** Route helpers shared by middleware, server actions and tests. Pure functions only. */

export const PROTECTED_PREFIXES = [
  "/dashboard",
  "/create",
  "/projects",
  "/templates",
  "/explore",
  "/credits",
  "/subscription",
  "/settings",
  "/help",
  "/onboarding",
] as const;

export const AUTH_PAGES = ["/login", "/signup", "/forgot-password"] as const;

function matchesPrefix(pathname: string, prefix: string) {
  return pathname === prefix || pathname.startsWith(prefix + "/");
}

export function isProtectedPath(pathname: string): boolean {
  return PROTECTED_PREFIXES.some((p) => matchesPrefix(pathname, p));
}

export function isAuthPagePath(pathname: string): boolean {
  return AUTH_PAGES.some((p) => matchesPrefix(pathname, p));
}

/**
 * Only allow same-origin relative redirects ("/foo"), never "//evil.com",
 * "/\\evil.com" or absolute URLs. Prevents open-redirect attacks via ?next=.
 */
export function safeRedirectPath(input: string | null | undefined, fallback = "/dashboard"): string {
  if (!input || typeof input !== "string") return fallback;
  if (!input.startsWith("/") || input.startsWith("//") || input.startsWith("/\\")) return fallback;
  if (/[\u0000-\u001f]/.test(input)) return fallback;
  try {
    const url = new URL(input, "http://local.invalid");
    if (url.origin !== "http://local.invalid") return fallback;
    return url.pathname + url.search + url.hash;
  } catch {
    return fallback;
  }
}

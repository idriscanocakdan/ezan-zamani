import "server-only";
import { cookies } from "next/headers";
import { pendingIdeaSchema } from "@/lib/validation";

/**
 * An idea typed before the visitor has an account. It survives the trip through
 * signup / email verification / OAuth and becomes their first project in /start.
 * Stored in an httpOnly cookie (same device) and, for email signup, in the user's
 * metadata (so verifying from another device still works).
 */
const COOKIE = "nova_pending_idea";

export async function rememberIdea(raw: unknown) {
  const idea = pendingIdeaSchema.safeParse(typeof raw === "string" ? raw : undefined);
  if (!idea.success || !idea.data) return undefined;
  (await cookies()).set(COOKIE, idea.data, {
    httpOnly: true,
    sameSite: "lax",
    secure: process.env.NODE_ENV === "production",
    path: "/",
    maxAge: 60 * 60 * 24,
  });
  return idea.data;
}

export async function peekIdea(): Promise<string | undefined> {
  const raw = (await cookies()).get(COOKIE)?.value;
  const parsed = pendingIdeaSchema.safeParse(raw);
  return parsed.success ? parsed.data : undefined;
}

export async function forgetIdea() {
  (await cookies()).delete(COOKIE);
}

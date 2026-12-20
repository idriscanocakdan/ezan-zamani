import { z } from "zod";

/**
 * Public env vars are inlined by Next.js at build time, so they must be
 * referenced explicitly (no dynamic `process.env[key]`).
 */
const publicSchema = z.object({
  NEXT_PUBLIC_SUPABASE_URL: z.url(),
  NEXT_PUBLIC_SUPABASE_ANON_KEY: z.string().min(20),
  NEXT_PUBLIC_SITE_URL: z.url().default("http://localhost:3000"),
  NEXT_PUBLIC_AUTH_GOOGLE_ENABLED: z.enum(["true", "false"]).default("false"),
  NEXT_PUBLIC_AUTH_APPLE_ENABLED: z.enum(["true", "false"]).default("false"),
});

export type PublicEnv = z.infer<typeof publicSchema>;

let cached: PublicEnv | null = null;

export function publicEnv(): PublicEnv {
  if (cached) return cached;
  const parsed = publicSchema.safeParse({
    NEXT_PUBLIC_SUPABASE_URL: process.env.NEXT_PUBLIC_SUPABASE_URL,
    NEXT_PUBLIC_SUPABASE_ANON_KEY: process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY,
    NEXT_PUBLIC_SITE_URL: process.env.NEXT_PUBLIC_SITE_URL || undefined,
    NEXT_PUBLIC_AUTH_GOOGLE_ENABLED: process.env.NEXT_PUBLIC_AUTH_GOOGLE_ENABLED || undefined,
    NEXT_PUBLIC_AUTH_APPLE_ENABLED: process.env.NEXT_PUBLIC_AUTH_APPLE_ENABLED || undefined,
  });
  if (!parsed.success) {
    throw new Error(
      `Invalid public environment configuration: ${parsed.error.issues
        .map((i) => i.path.join("."))
        .join(", ")}. Copy apps/web/.env.example to apps/web/.env.local.`,
    );
  }
  cached = parsed.data;
  return cached;
}

/** Server-only secret. Throws if called without configuration. */
export function serviceRoleKey(): string {
  if (typeof window !== "undefined") {
    throw new Error("serviceRoleKey() must never be called in the browser");
  }
  const key = process.env.SUPABASE_SERVICE_ROLE_KEY;
  if (!key) throw new Error("SUPABASE_SERVICE_ROLE_KEY is not configured");
  return key;
}

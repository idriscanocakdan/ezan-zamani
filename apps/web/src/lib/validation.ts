import { z } from "zod";

export const emailSchema = z.string().trim().toLowerCase().pipe(z.email("Enter a valid email address").max(254));

export const passwordSchema = z
  .string()
  .min(8, "Use at least 8 characters")
  .max(72, "Use at most 72 characters")
  .regex(/[a-zA-Z]/, "Include at least one letter")
  .regex(/[0-9]/, "Include at least one number");

export const signUpSchema = z.object({
  fullName: z.string().trim().min(1, "Enter your name").max(120),
  email: emailSchema,
  password: passwordSchema,
});

export const signInSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "Enter your password").max(72),
});

export const forgotPasswordSchema = z.object({ email: emailSchema });

export const resetPasswordSchema = z
  .object({ password: passwordSchema, confirm: z.string() })
  .refine((d) => d.password === d.confirm, { message: "Passwords do not match", path: ["confirm"] });

export const profileSchema = z.object({
  fullName: z.string().trim().min(1, "Enter your name").max(120),
});

export const PLATFORMS = ["web", "mobile", "universal"] as const;

export const createProjectSchema = z.object({
  prompt: z.string().trim().min(10, "Describe your app in at least 10 characters").max(8000),
  platform: z.enum(PLATFORMS).default("web"),
});

export const renameProjectSchema = z.object({
  id: z.uuid(),
  name: z.string().trim().min(1, "Name is required").max(80),
});

export const projectIdSchema = z.object({ id: z.uuid() });

/** Derive a short project name from a natural-language prompt. */
export function projectNameFromPrompt(prompt: string): string {
  const cleaned = prompt
    .replace(/\s+/g, " ")
    .trim()
    .replace(/^(please\s+)?(build|create|make|generate|design)\s+(me\s+|us\s+)?/i, "")
    .replace(/^(a|an|the)\s+/i, "")
    .split(/[.!?,;:\n]| - /)[0]
    .trim();
  const base = cleaned || "Untitled app";
  const words = base.split(" ").slice(0, 6).join(" ").replace(/[\s,;:\-–—]+$/, "");
  const name = words.length > 60 ? words.slice(0, 57).trimEnd() + "…" : words;
  return name.charAt(0).toUpperCase() + name.slice(1);
}

export type FieldErrors = Record<string, string[] | undefined>;
export type ActionState = { ok?: boolean; error?: string; message?: string; fieldErrors?: FieldErrors };

export function fieldErrors(error: z.ZodError): FieldErrors {
  return z.flattenError(error).fieldErrors as FieldErrors;
}

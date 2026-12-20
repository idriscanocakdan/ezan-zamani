import { z } from "zod";

export const emailSchema = z.string().trim().toLowerCase().pipe(z.email("Geçerli bir e-posta adresi gir").max(254));

export const passwordSchema = z
  .string()
  .min(8, "En az 8 karakter kullan")
  .max(72, "En fazla 72 karakter kullanabilirsin")
  .regex(/[a-zA-ZçğıöşüÇĞİÖŞÜ]/, "En az bir harf ekle")
  .regex(/[0-9]/, "En az bir rakam ekle");

export const IDEA_MIN = 10;
export const IDEA_MAX = 8000;

export const ideaSchema = z
  .string()
  .trim()
  .min(IDEA_MIN, `Fikrini biraz daha anlat (en az ${IDEA_MIN} karakter)`)
  .max(IDEA_MAX, `Fikrin en fazla ${IDEA_MAX} karakter olabilir`);

/** An idea carried through signup is optional and silently dropped if invalid. */
export const pendingIdeaSchema = z
  .string()
  .trim()
  .max(IDEA_MAX)
  .optional()
  .transform((v) => (v && v.length >= IDEA_MIN ? v : undefined));

export const signUpSchema = z.object({
  email: emailSchema,
  password: passwordSchema,
  idea: pendingIdeaSchema,
});

export const signInSchema = z.object({
  email: emailSchema,
  password: z.string().min(1, "Şifreni gir").max(72),
});

export const forgotPasswordSchema = z.object({ email: emailSchema });

export const resetPasswordSchema = z
  .object({ password: passwordSchema, confirm: z.string() })
  .refine((d) => d.password === d.confirm, { message: "Şifreler eşleşmiyor", path: ["confirm"] });

export const profileSchema = z.object({
  fullName: z.string().trim().min(1, "Adını gir").max(120),
});

export const createProjectSchema = z.object({ idea: ideaSchema });

export const renameProjectSchema = z.object({
  id: z.uuid(),
  name: z.string().trim().min(1, "Ad gerekli").max(80),
});

export const projectIdSchema = z.object({ id: z.uuid() });

/** Derive a short project name from a natural-language idea. Handles Turkish and English phrasing. */
export function projectNameFromPrompt(prompt: string): string {
  const cleaned = prompt
    .replace(/\s+/g, " ")
    .trim()
    .replace(/^(please\s+)?(build|create|make|generate|design)\s+(me\s+|us\s+)?/i, "")
    .replace(/^(a|an|the)\s+/i, "")
    .replace(/^(bana|bize|benim için)\s+/i, "")
    .replace(/^(bir)\s+/i, "")
    .split(/[.!?,;:\n]| - /)[0]
    .replace(/\s+(yap|oluştur|geliştir|tasarla|istiyorum|lazım)$/i, "")
    .replace(/\s+(yapar mısın|yapabilir misin)$/i, "")
    .trim();
  const base = cleaned || "Yeni uygulama";
  const words = base.split(" ").slice(0, 6).join(" ").replace(/[\s,;:\-–—]+$/, "");
  const name = words.length > 60 ? words.slice(0, 57).trimEnd() + "…" : words;
  return name.charAt(0).toLocaleUpperCase("tr-TR") + name.slice(1);
}

export type FieldErrors = Record<string, string[] | undefined>;
export type ActionState = { ok?: boolean; error?: string; message?: string; fieldErrors?: FieldErrors };

export function fieldErrors(error: z.ZodError): FieldErrors {
  return z.flattenError(error).fieldErrors as FieldErrors;
}

"use server";

import { headers } from "next/headers";
import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";
import { publicEnv } from "@/lib/env";
import { safeRedirectPath } from "@/lib/routes";
import { peekIdea, rememberIdea } from "@/lib/pending-idea";
import { consumePendingIdea } from "@/lib/projects";
import {
  type ActionState,
  fieldErrors,
  forgotPasswordSchema,
  resetPasswordSchema,
  signInSchema,
  signUpSchema,
} from "@/lib/validation";

async function siteUrl() {
  const configured = publicEnv().NEXT_PUBLIC_SITE_URL;
  if (configured) return configured.replace(/\/$/, "");
  const h = await headers();
  return `${h.get("x-forwarded-proto") ?? "http"}://${h.get("host")}`;
}

export async function signUp(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const parsed = signUpSchema.safeParse({
    email: formData.get("email"),
    password: formData.get("password"),
    idea: (formData.get("idea") as string | null) || (await peekIdea()),
  });
  if (!parsed.success) return { error: "Lütfen işaretli alanları düzelt.", fieldErrors: fieldErrors(parsed.error) };

  await rememberIdea(parsed.data.idea);
  const supabase = await createClient();
  const { data, error } = await supabase.auth.signUp({
    email: parsed.data.email,
    password: parsed.data.password,
    options: {
      // Kept server-side so the idea survives verifying the email on another device.
      data: parsed.data.idea ? { pending_idea: parsed.data.idea } : {},
      emailRedirectTo: `${await siteUrl()}/auth/callback?next=/start`,
    },
  });
  if (error) {
    if (error.code === "weak_password") return { error: "Bu şifre çok zayıf. Daha güçlü bir şifre seç." };
    if (error.status === 429) return { error: "Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene." };
    return { error: "Hesap oluşturulamadı. Lütfen tekrar dene." };
  }

  // Only when email confirmation is disabled: the account is live now, build the app immediately.
  if (data.session && data.user) redirect(await consumePendingIdea(data.user));
  return {
    ok: true,
    message: `${parsed.data.email} adresine bir doğrulama bağlantısı gönderdik. Bağlantıyı açtığında ${
      parsed.data.idea ? "uygulaman hemen oluşturulmaya başlayacak" : "hesabın etkinleşecek"
    }.`,
  };
}

export async function signIn(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const parsed = signInSchema.safeParse({ email: formData.get("email"), password: formData.get("password") });
  if (!parsed.success) return { error: "Lütfen işaretli alanları düzelt.", fieldErrors: fieldErrors(parsed.error) };

  const supabase = await createClient();
  const { data, error } = await supabase.auth.signInWithPassword(parsed.data);
  if (error || !data.user) {
    if (error?.code === "email_not_confirmed") {
      return { error: "Önce e-posta adresini doğrula. Gelen kutundaki bağlantıyı aç." };
    }
    return { error: "E-posta veya şifre hatalı." };
  }
  // A pending idea always wins: create the app and open its workspace directly
  // (redirecting the action to /start would leave /start in the address bar).
  const destination = await consumePendingIdea(data.user);
  redirect(destination !== "/dashboard" ? destination : safeRedirectPath(formData.get("next") as string | null));
}

export async function signInWithProvider(formData: FormData) {
  const provider = formData.get("provider");
  if (provider !== "google" && provider !== "apple") throw new Error("Unsupported provider");
  await rememberIdea(formData.get("idea"));
  const next = safeRedirectPath(formData.get("next") as string | null, "/start");

  const supabase = await createClient();
  const { data, error } = await supabase.auth.signInWithOAuth({
    provider,
    options: { redirectTo: `${await siteUrl()}/auth/callback?next=${encodeURIComponent(next)}` },
  });
  if (error || !data.url) {
    redirect(`/login?error=${encodeURIComponent("Bu giriş yöntemi şu anda kullanılamıyor.")}`);
  }
  redirect(data.url);
}

export async function requestPasswordReset(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const parsed = forgotPasswordSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Geçerli bir e-posta adresi gir.", fieldErrors: fieldErrors(parsed.error) };

  const supabase = await createClient();
  const { error } = await supabase.auth.resetPasswordForEmail(parsed.data.email, {
    redirectTo: `${await siteUrl()}/auth/callback?next=/reset-password`,
  });
  if (error && error.status === 429) return { error: "Çok fazla istek gönderildi. Biraz bekleyip tekrar dene." };
  // Never reveal whether the account exists.
  return { ok: true, message: "Bu adrese kayıtlı bir hesap varsa, şifre sıfırlama bağlantısı yolda." };
}

export async function updatePassword(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const parsed = resetPasswordSchema.safeParse(Object.fromEntries(formData));
  if (!parsed.success) return { error: "Lütfen işaretli alanları düzelt.", fieldErrors: fieldErrors(parsed.error) };

  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return { error: "Sıfırlama bağlantının süresi dolmuş. Yeni bir bağlantı iste." };

  const { error } = await supabase.auth.updateUser({ password: parsed.data.password });
  if (error) {
    if (error.code === "same_password") return { error: "Yeni şifren eskisinden farklı olmalı." };
    return { error: "Şifre güncellenemedi. Lütfen tekrar dene." };
  }
  redirect("/dashboard?password=updated");
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}

"use client";

import { useActionState, useState } from "react";
import { updateAppIdentity, updateStoreListing } from "@/app/(app)/projects/[id]/publish/actions";
import { Input, Label, FieldError, Textarea } from "@/components/ui/input";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import type { AppConfig } from "@/lib/data";
import type { ActionState } from "@/lib/validation";
import { cn } from "@/lib/utils";

function Counted({
  name, label, max, defaultValue, errors, multiline, hint, placeholder, type,
}: {
  name: string; label: string; max?: number; defaultValue: string | null; errors?: string[];
  multiline?: boolean; hint?: string; placeholder?: string; type?: string;
}) {
  const [value, setValue] = useState(defaultValue ?? "");
  const over = max !== undefined && value.length > max;
  const props = {
    id: name, name, value, placeholder,
    onChange: (e: React.ChangeEvent<HTMLInputElement & HTMLTextAreaElement>) => setValue(e.target.value),
    "aria-invalid": !!errors?.length || over,
    "aria-describedby": `${name}-hint`,
  };
  return (
    <div>
      <div className="flex items-baseline justify-between">
        <Label htmlFor={name}>{label}</Label>
        {max !== undefined && (
          <span className={cn("mb-1.5 text-xs tabular-nums", over ? "text-danger" : "text-fg-subtle")}>{value.length}/{max}</span>
        )}
      </div>
      {multiline ? <Textarea rows={5} {...props} /> : <Input type={type} {...props} />}
      <FieldError messages={errors} />
      {hint && !errors?.length && <p id={`${name}-hint`} className="mt-1.5 text-xs text-fg-subtle">{hint}</p>}
    </div>
  );
}

function Status({ state }: { state: ActionState }) {
  if (state.error) return <Alert>{state.error}</Alert>;
  if (state.ok) return <Alert tone="success">{state.message}</Alert>;
  return null;
}

export function IdentityForm({ projectId, config }: { projectId: string; config: AppConfig }) {
  const [state, action] = useActionState<ActionState, FormData>(updateAppIdentity, {});
  const fe = state.fieldErrors ?? {};
  return (
    <form action={action} className="space-y-4" data-testid="identity-form">
      <input type="hidden" name="projectId" value={projectId} />
      <Status state={state} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Counted name="app_name" label="Uygulama adı" max={30} defaultValue={config.app_name} errors={fe.app_name} hint="Mağazada görünen ad." />
        <Counted name="version_name" label="Sürüm" defaultValue={config.version_name} errors={fe.version_name} hint="Örn. 1.0.0" />
        <Counted name="ios_bundle_id" label="iOS bundle kimliği" defaultValue={config.ios_bundle_id} errors={fe.ios_bundle_id} placeholder="com.sirketin.uygulama" hint="App Store Connect'teki kimlikle aynı olmalı." />
        <Counted name="android_package" label="Android paket adı" defaultValue={config.android_package} errors={fe.android_package} placeholder="com.sirketin.uygulama" hint="Yayından sonra değiştirilemez." />
      </div>
      <SubmitButton pendingText="Kaydediliyor…">Kimliği kaydet</SubmitButton>
    </form>
  );
}

export function ListingForm({ projectId, config }: { projectId: string; config: AppConfig }) {
  const [state, action] = useActionState<ActionState, FormData>(updateStoreListing, {});
  const fe = state.fieldErrors ?? {};
  return (
    <form action={action} className="space-y-4" data-testid="listing-form">
      <input type="hidden" name="projectId" value={projectId} />
      <Status state={state} />
      <div className="grid gap-4 sm:grid-cols-2">
        <Counted name="subtitle" label="Alt başlık (App Store)" max={30} defaultValue={config.subtitle} errors={fe.subtitle} />
        <Counted name="category" label="Kategori" max={50} defaultValue={config.category} errors={fe.category} placeholder="Örn. Yaşam Tarzı" />
      </div>
      <Counted name="short_description" label="Kısa açıklama (Google Play)" max={80} defaultValue={config.short_description} errors={fe.short_description} />
      <Counted name="description" label="Açıklama" max={4000} defaultValue={config.description} errors={fe.description} multiline />
      <Counted name="keywords" label="Anahtar kelimeler (App Store)" max={100} defaultValue={config.keywords} errors={fe.keywords} hint="Virgülle ayır: emlak,ilan,kiralık" />
      <Counted name="promotional_text" label="Tanıtım metni (App Store)" max={170} defaultValue={config.promotional_text} errors={fe.promotional_text} />
      <Counted name="release_notes" label="Bu sürümdeki yenilikler" max={4000} defaultValue={config.release_notes} errors={fe.release_notes} multiline />
      <div className="grid gap-4 sm:grid-cols-2">
        <Counted name="support_url" label="Destek adresi" type="url" defaultValue={config.support_url} errors={fe.support_url} placeholder="https://" />
        <Counted name="privacy_policy_url" label="Gizlilik politikası adresi" type="url" defaultValue={config.privacy_policy_url} errors={fe.privacy_policy_url} placeholder="https://" hint="İki mağaza için de zorunlu." />
      </div>
      <SubmitButton pendingText="Kaydediliyor…">Mağaza bilgilerini kaydet</SubmitButton>
    </form>
  );
}

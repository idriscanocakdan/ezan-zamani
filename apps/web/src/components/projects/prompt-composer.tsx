"use client";

import { useActionState, useRef, useState } from "react";
import { ArrowUp, Globe, Layers, Smartphone } from "lucide-react";
import { createProject } from "@/app/(app)/projects/actions";
import { SubmitButton } from "@/components/ui/submit-button";
import { Alert } from "@/components/ui/alert";
import { cn } from "@/lib/utils";
import type { ActionState } from "@/lib/validation";

const PLATFORM_OPTIONS = [
  { value: "web", label: "Web", Icon: Globe },
  { value: "mobile", label: "iOS & Android", Icon: Smartphone },
  { value: "universal", label: "Web + Mobile", Icon: Layers },
] as const;

export function PromptComposer({
  examples = [],
  autoFocus,
  size = "lg",
}: {
  examples?: string[];
  autoFocus?: boolean;
  size?: "md" | "lg";
}) {
  const [state, action] = useActionState<ActionState, FormData>(createProject, {});
  const [platform, setPlatform] = useState<(typeof PLATFORM_OPTIONS)[number]["value"]>("web");
  const [prompt, setPrompt] = useState("");
  const formRef = useRef<HTMLFormElement>(null);

  return (
    <div className="space-y-3">
      <form ref={formRef} action={action} className="group relative rounded-2xl border border-border bg-bg-elevated p-2 shadow-card transition-colors focus-within:border-accent/60">
        <input type="hidden" name="platform" value={platform} />
        <label htmlFor="prompt" className="sr-only">Describe the app you want to build</label>
        <textarea
          id="prompt"
          name="prompt"
          value={prompt}
          onChange={(e) => setPrompt(e.target.value)}
          onKeyDown={(e) => {
            if (e.key === "Enter" && (e.metaKey || e.ctrlKey)) formRef.current?.requestSubmit();
          }}
          autoFocus={autoFocus}
          maxLength={8000}
          rows={size === "lg" ? 4 : 3}
          placeholder="Describe your app… e.g. “A real estate app where agents list properties and buyers book viewings”"
          aria-invalid={!!state.fieldErrors?.prompt}
          className="w-full resize-none bg-transparent px-3 py-2.5 text-base text-fg placeholder:text-fg-subtle focus:outline-none focus-visible:shadow-none"
        />
        <div className="flex flex-wrap items-center justify-between gap-2 px-1 pb-1">
          <div role="radiogroup" aria-label="Target platform" className="flex flex-wrap gap-1.5">
            {PLATFORM_OPTIONS.map(({ value, label, Icon }) => (
              <button
                key={value}
                type="button"
                role="radio"
                aria-checked={platform === value}
                onClick={() => setPlatform(value)}
                className={cn(
                  "inline-flex h-8 items-center gap-1.5 rounded-lg border px-2.5 text-xs font-medium transition-colors",
                  platform === value
                    ? "border-accent/40 bg-accent-soft text-accent"
                    : "border-border text-fg-muted hover:text-fg",
                )}
              >
                <Icon className="h-3.5 w-3.5" />
                {label}
              </button>
            ))}
          </div>
          <SubmitButton size="sm" className="ml-auto h-9 rounded-xl px-4" disabled={prompt.trim().length < 10} pendingText="Creating…">
            Build <ArrowUp className="h-4 w-4" />
          </SubmitButton>
        </div>
      </form>
      {state.error && <Alert>{state.fieldErrors?.prompt?.[0] ?? state.error}</Alert>}
      {examples.length > 0 && (
        <div className="flex flex-wrap gap-2">
          {examples.map((ex) => (
            <button
              key={ex}
              type="button"
              onClick={() => setPrompt(ex)}
              className="rounded-full border border-border bg-bg-elevated px-3 py-1.5 text-xs text-fg-muted transition-colors hover:border-border-strong hover:text-fg"
            >
              {ex}
            </button>
          ))}
        </div>
      )}
    </div>
  );
}

export const EXAMPLE_PROMPTS = [
  "A real estate app with listings, filters and viewing bookings",
  "A habit tracker with streaks and reminders",
  "A restaurant site with menu, reservations and online orders",
  "A CRM to track leads, deals and follow-ups",
];

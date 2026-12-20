import type { Metadata } from "next";
import { PageHeader } from "@/components/app/page-header";
import { PromptComposer, EXAMPLE_PROMPTS } from "@/components/projects/prompt-composer";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = { title: "Create App" };

const TIPS = [
  { title: "Say who it's for", body: "“…for dog walkers to manage clients and payments.”" },
  { title: "List key screens", body: "“Home feed, profile, booking calendar and checkout.”" },
  { title: "Mention data & logins", body: "“Users sign in with Google and save favourites.”" },
  { title: "Describe the style", body: "“Dark, minimal, with rounded cards and a teal accent.”" },
];

export default function CreatePage() {
  return (
    <div className="mx-auto max-w-3xl">
      <PageHeader title="Create a new app" description="Describe what you want in plain language. Be as specific as you like." />
      <PromptComposer examples={EXAMPLE_PROMPTS} autoFocus />
      <h2 className="mb-3 mt-10 text-sm font-semibold text-fg-muted">Tips for great results</h2>
      <div className="grid gap-3 sm:grid-cols-2">
        {TIPS.map((t) => (
          <Card key={t.title} className="p-4">
            <p className="text-sm font-semibold">{t.title}</p>
            <p className="mt-1 text-sm text-fg-muted">{t.body}</p>
          </Card>
        ))}
      </div>
    </div>
  );
}

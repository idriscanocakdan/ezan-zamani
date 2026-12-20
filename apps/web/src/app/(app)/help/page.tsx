import type { Metadata } from "next";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = { title: "Help Center" };

const FAQ = [
  { q: "How do I create an app?", a: "Open Create App (or use the prompt on Home), describe what you want, choose Web, Mobile or both, and press Build. NOVA saves a project with your request." },
  { q: "What are credits?", a: "Credits measure AI usage. Generating code, chatting with NOVA and running mobile builds consume credits. Your balance and every transaction are listed on the Credits page." },
  { q: "How many projects can I have?", a: "Each plan has a limit on active projects (Free: 3). Archived projects don't count — archive one from My Projects to free a slot." },
  { q: "Is my project private?", a: "Yes. Every project is protected by database row-level security: only your account can read or change it." },
  { q: "Can I publish to the App Store and Google Play?", a: "Mobile builds use Expo EAS with your own Apple and Google developer accounts. NOVA never claims a submission succeeded unless the build and upload actually did." },
  { q: "Can I export my code?", a: "Code export and GitHub sync are included in Pro and Business plans once the generation workspace ships." },
];

export default function HelpPage() {
  return (
    <div className="max-w-3xl">
      <PageHeader title="Help Center" description="Answers to common questions." />
      <div className="space-y-3">
        {FAQ.map((item) => (
          <Card key={item.q} className="p-0">
            <details className="group p-5">
              <summary className="cursor-pointer list-none font-medium marker:hidden">
                <span className="flex items-center justify-between gap-4">
                  {item.q}
                  <span className="text-fg-subtle transition-transform group-open:rotate-45">+</span>
                </span>
              </summary>
              <p className="mt-3 text-sm text-fg-muted">{item.a}</p>
            </details>
          </Card>
        ))}
      </div>
    </div>
  );
}

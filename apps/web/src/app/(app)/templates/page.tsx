import type { Metadata } from "next";
import { LayoutTemplate } from "lucide-react";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";
import { Badge } from "@/components/ui/badge";

export const metadata: Metadata = { title: "Templates" };

const PLANNED = ["E-commerce", "Real estate", "Social media", "Booking", "Restaurant", "Education", "Finance dashboard", "Fitness", "Productivity", "AI chatbot", "CRM", "Portfolio"];

export default function TemplatesPage() {
  return (
    <div>
      <PageHeader title="Templates" description="Runnable starter projects you can customize with AI." />
      <Card className="mb-6 flex items-start gap-4 p-5">
        <LayoutTemplate className="mt-0.5 h-5 w-5 shrink-0 text-accent" />
        <p className="text-sm text-fg-muted">
          Templates are real starter codebases, so they ship together with the code generation and preview engine.
          Until then, describe any of these in <strong className="text-fg">Create App</strong> to start a project.
        </p>
      </Card>
      <ul className="grid grid-cols-2 gap-3 sm:grid-cols-3 lg:grid-cols-4">
        {PLANNED.map((name) => (
          <li key={name}>
            <Card className="flex items-center justify-between p-4">
              <span className="text-sm font-medium">{name}</span>
              <Badge>Planned</Badge>
            </Card>
          </li>
        ))}
      </ul>
    </div>
  );
}

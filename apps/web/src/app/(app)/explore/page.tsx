import type { Metadata } from "next";
import { Compass } from "lucide-react";
import { PageHeader } from "@/components/app/page-header";
import { Card } from "@/components/ui/card";

export const metadata: Metadata = { title: "Explore" };

export default function ExplorePage() {
  return (
    <div>
      <PageHeader title="Explore" description="Discover apps the community has built with NOVA." />
      <Card className="flex flex-col items-center gap-2 px-6 py-16 text-center">
        <Compass className="h-8 w-8 text-fg-subtle" />
        <p className="font-medium">Nothing published yet</p>
        <p className="max-w-md text-sm text-fg-muted">
          When makers publish their apps to the gallery they will appear here. Publishing becomes available
          once apps can run in live preview.
        </p>
      </Card>
    </div>
  );
}

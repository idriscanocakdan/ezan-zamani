import "server-only";
import { createClient } from "@/lib/supabase/server";
import { friendlyDbError } from "@/lib/errors";
import { pendingIdeaSchema, projectNameFromPrompt } from "@/lib/validation";
import { forgetIdea, peekIdea } from "@/lib/pending-idea";

/** Create a project from an idea. Stage/status are forced to idea/draft by the database. */
export async function createProjectFromIdea(ownerId: string, idea: string) {
  const supabase = await createClient();
  const { data, error } = await supabase
    .from("projects")
    .insert({
      owner_id: ownerId,
      name: projectNameFromPrompt(idea),
      prompt: idea,
      description: idea.slice(0, 280),
      platform: "universal", // decided by the AI in the PLAN stage, never asked from the user
    })
    .select("id")
    .single();
  if (error || !data) return { error: friendlyDbError(error) } as const;
  return { id: data.id } as const;
}

/**
 * Turn the idea a visitor typed before having an account into their first project.
 * Returns where to send the user: the new workspace, or the home screen.
 * Consumes the idea first (cookie + account metadata) so it can never create duplicates.
 */
export async function consumePendingIdea(user: { id: string; user_metadata?: Record<string, unknown> }): Promise<string> {
  const supabase = await createClient();
  const fromCookie = await peekIdea();
  const fromMetadata = pendingIdeaSchema.safeParse(user.user_metadata?.pending_idea);
  const idea = fromCookie ?? (fromMetadata.success ? fromMetadata.data : undefined);

  await forgetIdea();
  if (user.user_metadata?.pending_idea) {
    await supabase.auth.updateUser({ data: { pending_idea: null } });
  }
  if (!idea) return "/dashboard";

  const result = await createProjectFromIdea(user.id, idea);
  if ("error" in result) return `/dashboard?error=${encodeURIComponent(result.error ?? "")}`;
  return `/projects/${result.id}`;
}

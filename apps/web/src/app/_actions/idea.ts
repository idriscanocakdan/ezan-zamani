"use server";

import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";
import { getUser } from "@/lib/data";
import { createProjectFromIdea } from "@/lib/projects";
import { rememberIdea } from "@/lib/pending-idea";
import { type ActionState, createProjectSchema, fieldErrors } from "@/lib/validation";

/**
 * The single entry point of the product: "Hayalindeki uygulamayı oluştur".
 * Signed in → the project is created and the user lands in its workspace.
 * Visitor → the idea is kept and they go straight to signup; it is built right after.
 */
export async function submitIdea(_prev: ActionState, formData: FormData): Promise<ActionState> {
  const parsed = createProjectSchema.safeParse({ idea: formData.get("idea") });
  if (!parsed.success) return { error: "Fikrini biraz daha anlat.", fieldErrors: fieldErrors(parsed.error) };

  const user = await getUser();
  if (!user) {
    await rememberIdea(parsed.data.idea);
    redirect("/signup");
  }

  const result = await createProjectFromIdea(user.id, parsed.data.idea);
  if ("error" in result) return { error: result.error };
  revalidatePath("/dashboard");
  revalidatePath("/projects");
  redirect(`/projects/${result.id}`);
}

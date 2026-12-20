/** Map database / PostgREST errors to user-facing messages without leaking internals. */
export function friendlyDbError(error: { message?: string; code?: string; hint?: string } | null | undefined): string {
  if (!error) return "Something went wrong.";
  const msg = error.message ?? "";
  if (msg.includes("project_limit_reached")) {
    return "You've reached your plan's active project limit. Archive a project or upgrade your plan.";
  }
  if (msg.includes("insufficient_credits")) return "You don't have enough credits for this action.";
  if (error.code === "42501") return "You don't have permission to do that.";
  if (error.code === "23514") return "Some of the values you entered are not allowed.";
  return "Something went wrong. Please try again.";
}

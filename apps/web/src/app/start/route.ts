import { NextResponse, type NextRequest } from "next/server";
import { createClient } from "@/lib/supabase/server";
import { consumePendingIdea } from "@/lib/projects";

/**
 * Landing point after email verification / OAuth. If the visitor typed an idea
 * before creating an account, it becomes their first project right away — no
 * intermediate screens. Idempotent: the pending idea is cleared once consumed.
 */
export async function GET(request: NextRequest) {
  const { origin } = request.nextUrl;
  const supabase = await createClient();
  const {
    data: { user },
  } = await supabase.auth.getUser();
  if (!user) return NextResponse.redirect(`${origin}/login`);
  return NextResponse.redirect(`${origin}${await consumePendingIdea(user)}`);
}

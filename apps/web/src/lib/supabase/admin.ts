import "server-only";
import { createClient } from "@supabase/supabase-js";
import type { Database } from "@/lib/database.types";
import { publicEnv, serviceRoleKey } from "@/lib/env";

/**
 * Service-role client. BYPASSES RLS — use only in trusted server code
 * (webhooks, credit accounting, admin operations) after authorizing the caller.
 */
export function createAdminClient() {
  return createClient<Database>(publicEnv().NEXT_PUBLIC_SUPABASE_URL, serviceRoleKey(), {
    auth: { autoRefreshToken: false, persistSession: false },
  });
}

import { LogOut } from "lucide-react";
import { signOut } from "@/app/(auth)/actions";
import { Avatar } from "./avatar";
import type { ShellUser } from "./sidebar";

export function UserMenu({ user }: { user: ShellUser }) {
  return (
    <div className="flex items-center gap-3 rounded-2xl px-2 py-1.5">
      <Avatar name={user.name} url={user.avatarUrl} />
      <div className="min-w-0 flex-1">
        <p className="truncate text-sm font-medium">{user.name}</p>
        <p className="truncate text-xs text-fg-subtle">{user.email}</p>
      </div>
      <form action={signOut}>
        <button
          type="submit"
          aria-label="Çıkış yap"
          title="Çıkış yap"
          className="flex h-8 w-8 items-center justify-center rounded-lg text-fg-subtle hover:bg-bg-elevated hover:text-fg"
        >
          <LogOut className="h-4 w-4" />
        </button>
      </form>
    </div>
  );
}

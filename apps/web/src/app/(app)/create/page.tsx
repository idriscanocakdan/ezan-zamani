import { redirect } from "next/navigation";

/** Creating an app starts on the home screen — one place, one action. */
export default function CreatePage() {
  redirect("/dashboard");
}

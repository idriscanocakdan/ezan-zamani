/** Map database / PostgREST errors to user-facing Turkish messages without leaking internals. */
export function friendlyDbError(error: { message?: string; code?: string; hint?: string } | null | undefined): string {
  if (!error) return "Bir şeyler ters gitti.";
  const msg = error.message ?? "";
  if (msg.includes("project_limit_reached")) {
    return "Planındaki aktif uygulama sınırına ulaştın. Bir uygulamayı arşivle ya da planını yükselt.";
  }
  if (msg.includes("insufficient_credits")) return "Bu işlem için yeterli kredin yok.";
  if (msg.includes("pipeline_state_is_server_managed")) return "Uygulamanın durumu yalnızca NOVA tarafından güncellenebilir.";
  if (error.code === "42501") return "Bunu yapma yetkin yok.";
  if (error.code === "23514") return "Girdiğin değerlerden bazıları geçerli değil.";
  return "Bir şeyler ters gitti. Lütfen tekrar dene.";
}

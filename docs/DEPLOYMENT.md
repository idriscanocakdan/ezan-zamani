# Deployment

> Adım adım Türkçe kurulum (Supabase + Vercel + nova.idriscanocakdan.com): [YAYINA_ALMA.md](./YAYINA_ALMA.md).
> Migrations can also be applied from GitHub: Actions → "Veritabanını kur / güncelle" (`.github/workflows/deploy-database.yml`).

## 1. Supabase (hosted)
```bash
pnpm exec supabase login
pnpm exec supabase link --project-ref <project-ref>
pnpm exec supabase db push        # applies supabase/migrations
```
Then follow the *Hosted Supabase checklist* in [AUTH.md](./AUTH.md) (site URL,
redirect URLs, email templates, SMTP, OAuth providers).

To make yourself an administrator (SQL editor, as the project owner):
```sql
update public.profiles set role = 'admin' where email = 'you@example.com';
```

## 2. Web app
Any Node 20+ host that runs Next.js (Vercel, Fly.io, Render, a container).

Build: `pnpm install --frozen-lockfile && pnpm build` · Start: `pnpm --filter @nova/web start`

Environment variables:

| Variable | Scope | Notes |
|---|---|---|
| `NEXT_PUBLIC_SUPABASE_URL` | public | `https://<ref>.supabase.co` |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | public | anon / publishable key |
| `NEXT_PUBLIC_SITE_URL` | public | your app's public URL (used in auth emails) |
| `NEXT_PUBLIC_AUTH_GOOGLE_ENABLED` | public | `true` once Google is configured |
| `NEXT_PUBLIC_AUTH_APPLE_ENABLED` | public | `true` once Apple is configured |
| `SUPABASE_SERVICE_ROLE_KEY` | **secret** | server only; never prefix with `NEXT_PUBLIC_` |

Serve over HTTPS (HSTS is sent in production).

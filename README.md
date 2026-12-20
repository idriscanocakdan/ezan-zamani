# NOVA AI

**Fikrini yaz → Uygulaman hazır olsun → Yayınla.**

Describe an app idea in plain words. NOVA plans it, builds a real app (code,
database, auth), runs it, repairs and tests it, packages native iOS/Android
builds and takes it through App Store and Google Play publishing. The user
never needs technical knowledge.

> **Status:** Foundation and the idea→publish skeleton are done: single-CTA
> idea entry (works before signup too), auth, the 8-stage pipeline data model
> with database-enforced "no evidence, no success" rules, the workspace and the
> publish screen (store identity, listing, verified asset uploads, readiness).
> The AI planning/build agent, sandboxed preview and EAS builds are next — see
> [docs/ROADMAP.md](docs/ROADMAP.md). Nothing in the UI simulates features that
> don't exist yet.

- Product strategy (TR): [docs/PRODUCT_STRATEGY.md](docs/PRODUCT_STRATEGY.md)
- Architecture: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Auth & OAuth setup: [docs/AUTH.md](docs/AUTH.md)
- Deployment: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md) · Türkçe yayına alma rehberi: [docs/YAYINA_ALMA.md](docs/YAYINA_ALMA.md)

## Stack
Next.js 15 · React 19 · TypeScript · Tailwind CSS v4 · Supabase (Postgres, Auth, Storage) ·
Vitest · Playwright · pgTAP

## Prerequisites
- Node.js ≥ 20 and pnpm 10 (`corepack enable`)
- Docker (for the local Supabase stack)

## Local setup
```bash
pnpm install
pnpm db:start                        # starts local Supabase, applies migrations
cp apps/web/.env.example apps/web/.env.local
pnpm exec supabase status -o env     # copy ANON_KEY → NEXT_PUBLIC_SUPABASE_ANON_KEY,
                                     #      SERVICE_ROLE_KEY → SUPABASE_SERVICE_ROLE_KEY
pnpm dev                             # http://localhost:3000
```
Verification and password-reset emails land in Mailpit: http://127.0.0.1:54324.

## Tests
```bash
pnpm test        # unit tests (Vitest)
pnpm test:db     # database / RLS tests (pgTAP, needs `pnpm db:start`)
pnpm build && pnpm test:e2e   # end-to-end (Playwright, needs local Supabase + .env.local)
pnpm lint && pnpm typecheck
```

## Database changes
Add a new file in `supabase/migrations/` (never edit applied migrations), then:
```bash
pnpm db:reset    # re-applies all migrations locally
pnpm db:types    # regenerates apps/web/src/lib/database.types.ts
pnpm test:db
```

## Security model (summary)
Every table has RLS; users only ever see their own projects and data. Credits,
subscriptions and roles cannot be modified by clients. Secrets are server-only
environment variables. Details in [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#security-rules-enforced-in-the-database).

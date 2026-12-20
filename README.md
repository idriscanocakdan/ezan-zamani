# NOVA AI

Build real applications by describing them. NOVA plans, writes, runs and fixes
web and mobile apps from natural language.

> **Status:** Phase 1 (foundation) is complete: auth, database with row-level
> security, credits ledger, plans, project management and the dashboard.
> AI generation, sandboxed preview and mobile builds are in progress — see
> [docs/ROADMAP.md](docs/ROADMAP.md). Nothing in the UI simulates features that
> don't exist yet.

- Architecture: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Auth & OAuth setup: [docs/AUTH.md](docs/AUTH.md)
- Deployment: [docs/DEPLOYMENT.md](docs/DEPLOYMENT.md)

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

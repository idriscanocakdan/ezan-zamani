# NOVA AI — Architecture

NOVA AI turns natural-language descriptions into real, runnable applications
(web, iOS, Android). This document describes the system as built and as planned.
Sections marked **(planned)** are designed but not yet implemented — see
[ROADMAP.md](./ROADMAP.md) for status.

## Repository layout

```
.
├── apps/
│   └── web/                 Next.js 15 (App Router) dashboard + API (TypeScript, Tailwind v4)
│       ├── src/app/         Routes: (auth) pages, (app) dashboard, auth callbacks, onboarding
│       ├── src/components/  Design system (ui/), app shell (app/), project UI (projects/)
│       ├── src/lib/         Supabase clients, env validation, data access, validation, routes
│       └── tests/           unit/ (Vitest) and e2e/ (Playwright, against local Supabase)
├── packages/                (planned) ai/, sandbox/, codegen/, mobile-build/ shared packages
├── supabase/
│   ├── config.toml          Local stack config (auth, email templates, OAuth providers)
│   ├── migrations/          SQL migrations — the single source of truth for the schema
│   ├── templates/           Auth email templates (token_hash verification links)
│   └── tests/database/      pgTAP tests for RLS and business rules
└── docs/
```

## High-level components

```
            ┌──────────────────────────── Browser ─────────────────────────────┐
            │  Next.js client components (prompt composer, nav, forms)          │
            └──────────────┬────────────────────────────────────────────────────┘
                           │ Server Actions / Route Handlers (cookies carry the session)
            ┌──────────────▼──────────────┐
            │  Next.js server (apps/web)  │  middleware.ts refreshes the session and
            │  - auth actions             │  guards protected routes.
            │  - project actions          │  All user reads/writes use the *RLS-bound*
            │  - (planned) AI agent API   │  client; the service-role client is reserved
            └──────┬───────────────┬──────┘  for trusted server work (credits, webhooks).
                   │               │
     ┌─────────────▼───┐   ┌───────▼──────────────────────────┐
     │  Supabase       │   │  (planned) AI provider layer      │
     │  - Postgres+RLS │   │  Anthropic / OpenAI adapters,     │
     │  - Auth         │   │  streaming, tool-calling agent    │
     │  - Storage      │   └───────┬──────────────────────────┘
     └─────────────────┘           │ file edits, run requests
                           ┌───────▼──────────────────────────┐
                           │ (planned) Sandbox runner          │
                           │ isolated containers per project,  │
                           │ CPU/mem/time limits, no host      │
                           │ access, preview URL proxy         │
                           └───────────────────────────────────┘
```

## Authentication

- **Supabase Auth** via `@supabase/ssr`. Sessions live in HTTP-only cookies.
- `src/middleware.ts` calls `auth.getUser()` (validates the JWT against the auth
  server) on every request, refreshes tokens, redirects anonymous users away from
  protected routes and signed-in users away from auth pages.
- **Email/password** with mandatory email verification. Verification and
  password-reset emails use `token_hash` links handled by `/auth/confirm`
  (`verifyOtp`), so links work even when opened in another browser/device.
- **Google / Apple** via `signInWithOAuth` → provider → `/auth/callback`
  (`exchangeCodeForSession`, PKCE). Buttons appear only when the provider is
  enabled (`NEXT_PUBLIC_AUTH_*_ENABLED`). Setup: [AUTH.md](./AUTH.md).
- All `?next=` redirects pass through `safeRedirectPath` (blocks open redirects).
- New users are bootstrapped by the `on_auth_user_created` trigger: profile,
  Free subscription, credit account and a signup credit grant — atomically.
- First sign-in goes through `/onboarding` (sets `profiles.onboarded_at`).

## Data model

| Table | Purpose | Who can write |
|---|---|---|
| `plans` | Pricing, monthly credits, project limits, feature flags | admins |
| `profiles` | One row per auth user; `role` = `user` \| `admin` | owner (name/avatar/onboarding columns only) |
| `subscriptions` | Plan + provider status per user | service role (payment webhooks) |
| `credit_accounts` | Current balance (never negative) | `apply_credit_change()` only |
| `credit_transactions` | Immutable ledger of every credit change | `apply_credit_change()` only |
| `projects` | App projects; status, platform, prompt | owner |
| `project_files` | Current working tree (path → content) | owner |
| `project_versions` | Immutable snapshots for history/restore | owner (insert only) |
| `audit_logs` | Security-sensitive events | definer triggers only; admins read |

### Security rules enforced in the database

- RLS is enabled on **every** table; anonymous users can read only active plans.
- Ownership: projects, files and versions are visible only to their owner (admins read-only).
- Users can't change `role`, `email`, balances, ledger entries or subscriptions
  (column-level grants + revoked privileges).
- Credit changes go through `apply_credit_change()` which row-locks the account,
  rejects overdrafts (`insufficient_credits`) and writes the ledger in the same
  transaction. Only the service role may execute it.
- Plan quotas: a trigger rejects creating/unarchiving a project beyond the plan's
  `max_active_projects` (`project_limit_reached`).
- File paths reject absolute paths, `..` traversal and backslashes.
- Project ownership is immutable.
- Storage bucket `project-assets` is private; object keys must start with the owner's user id.

All of the above is covered by `supabase/tests/database/rls.test.sql`.

## Frontend

- Next.js App Router, React 19 Server Components by default; client components
  only for interactivity (forms via `useActionState`, nav state, theme).
- Design system in `src/components/ui` driven by CSS variables in `globals.css`
  (light + dark), exposed to Tailwind v4 via `@theme inline`.
- Responsive shell: sidebar on desktop; header + drawer + bottom tab bar on mobile.
- Security headers configured in `next.config.ts`.

## Planned subsystems

### AI provider layer (Phase 2) (planned)
`packages/ai`: a provider-agnostic interface (`generate`, `stream`, tool calls)
with Anthropic and OpenAI adapters selected per request from an admin-managed
model registry. Keys live only in server env vars. Every call is metered and
charged through `apply_credit_change()`; requests are refused up front if the
balance is insufficient.

### Generation agent (Phase 3) (planned)
A server-side agent loop with tools: `plan`, `list_files`, `read_file`,
`write_file`, `delete_file`, `run`, `read_logs`. Edits are applied to
`project_files`; each completed turn snapshots a `project_versions` row so any
state can be restored. Progress events (analyzing, planning, writing files,
installing, running, testing) are streamed to the UI from *actual* tool
execution — never simulated.

### Sandbox & preview (Phase 3–4) (planned)
Generated code never runs on the app server. A separate runner service starts
one container per active preview (Docker/gVisor or Firecracker) with:
no host mounts, dropped capabilities, read-only base image, CPU/memory/pid
limits, a wall-clock timeout, egress allowlist (package registries only), and
an authenticated reverse proxy for preview URLs. Build and runtime errors are
captured and fed back to the agent for automatic repair (bounded retries), and
a project is only marked `ready` after a successful run.

### Mobile builds (Phase 5) (planned)
Projects targeting mobile are generated as Expo (React Native) apps. Builds use
EAS Build with the user's own Expo/Apple/Google credentials; NOVA reports build
and submission status exactly as EAS returns it.

### Billing & admin (Phase 6) (planned)
Stripe (or equivalent) checkout with signed webhook verification writing
`subscriptions` and monthly credit grants via the service role. Admin panel
gated by `profiles.role = 'admin'` (`is_admin()` is already used by RLS).

# NOVA AI — Development roadmap

Status legend: ✅ done & tested · 🔜 next · ⏳ planned

## Phase 1 — Foundation ✅
- ✅ Repository inspected (empty), monorepo scaffolded (pnpm workspaces)
- ✅ Architecture documented ([ARCHITECTURE.md](./ARCHITECTURE.md))
- ✅ Supabase schema + migrations: profiles, plans, subscriptions, credit ledger,
  projects, project files, project versions, audit log, storage bucket
- ✅ Row-level security on every table, quota + credit rules in the database (24 pgTAP tests)
- ✅ Auth: email signup with verification, login, password reset, Google/Apple OAuth
  (provider config required), secure cookie sessions, route protection, onboarding
- ✅ Dashboard: all navigation sections, welcome + AI prompt input, recent projects,
  project status, credits, usage stats; light/dark; mobile layout
- ✅ Project records: create from prompt, rename, duplicate, archive/restore, delete
- ✅ Tests: 44 unit, 24 database, 17 end-to-end (real browser against local Supabase)

## Phase 2 — AI chat 🔜
- `packages/ai`: provider-agnostic interface, Anthropic + OpenAI adapters, streaming
- Model registry table (admin-managed availability per plan)
- `chat_messages` table + RLS; workspace chat UI with streaming responses
- Credit metering per AI call via `apply_credit_change()`; pre-flight balance check
- Rate limiting on AI endpoints (per user, per IP)
- Explicit "API key missing" state when no provider key is configured (no faked responses)

## Phase 3 — Code generation & preview ⏳
- Agent loop with file tools writing to `project_files`, version snapshots per turn
- Workspace layout: file explorer / chat / preview
- Sandbox runner service (isolated containers, limits, timeouts) + preview proxy

## Phase 4 — Self-repair & versioning ⏳
- Capture build/runtime errors → agent repair loop with bounded retries
- Version history UI, diff, restore; ZIP export; GitHub connect

## Phase 5 — Templates & mobile ⏳
- Real starter projects for the 12 template categories
- Expo project generation, EAS Build integration (user-owned credentials)

## Phase 6 — Monetization & admin ⏳
- Payment provider checkout + verified webhooks, monthly credit grants
- Admin panel: users, projects, plans/pricing, credits, AI providers/models,
  templates, build failures, health, announcements

## Phase 7 — Hardening & deploy ⏳
- Load/security testing, CSP, observability, deployment pipeline

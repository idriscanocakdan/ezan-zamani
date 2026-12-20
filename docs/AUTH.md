# Authentication setup

Email/password works out of the box. Google and Apple need provider credentials,
which you create in each provider's console and store **only** in Supabase /
environment variables — never in code.

## Email (local development)
`pnpm db:start` runs Supabase with Mailpit. Every verification and reset email is
captured at http://127.0.0.1:54324. Email confirmation is required
(`[auth.email] enable_confirmations = true`).

## Google
1. Google Cloud Console → APIs & Services → Credentials → *Create OAuth client ID* (Web).
2. Authorized redirect URI: `https://<project-ref>.supabase.co/auth/v1/callback`
   (local: `http://127.0.0.1:54321/auth/v1/callback`).
3. Hosted: Supabase Dashboard → Authentication → Providers → Google → paste client ID/secret.
   Local: set `SUPABASE_AUTH_EXTERNAL_GOOGLE_CLIENT_ID` / `SUPABASE_AUTH_EXTERNAL_GOOGLE_SECRET`
   and set `enabled = true` under `[auth.external.google]` in `supabase/config.toml`.
4. Set `NEXT_PUBLIC_AUTH_GOOGLE_ENABLED=true` in the web app env to show the button.

## Apple
1. Apple Developer → Identifiers: create a Services ID; enable *Sign in with Apple*;
   return URL `https://<project-ref>.supabase.co/auth/v1/callback`.
2. Create a Sign in with Apple key (.p8) and generate the client secret JWT
   (Supabase docs describe the steps); it expires every 6 months.
3. Configure in Supabase (Dashboard or `[auth.external.apple]` with
   `SUPABASE_AUTH_EXTERNAL_APPLE_CLIENT_ID` / `SUPABASE_AUTH_EXTERNAL_APPLE_SECRET`).
4. Set `NEXT_PUBLIC_AUTH_APPLE_ENABLED=true`.

## Hosted Supabase checklist
- Authentication → URL configuration: Site URL = your app URL; add
  `https://your-app/auth/callback` to Redirect URLs.
- Authentication → Email templates: copy `supabase/templates/confirmation.html`
  and `recovery.html` (they link to `/auth/confirm?token_hash=…`).
- Configure a real SMTP provider for production email delivery.

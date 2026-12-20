-- NOVA AI — core schema
-- Profiles, plans, subscriptions, credits, projects, project files & versions, audit log.
-- Every table has RLS enabled. Writes that affect money/credits/roles only happen
-- through SECURITY DEFINER functions or the service role.

create extension if not exists "pgcrypto" with schema extensions;

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------
create type public.user_role as enum ('user', 'admin');
create type public.project_platform as enum ('web', 'mobile', 'universal');
create type public.project_status as enum ('draft', 'generating', 'building', 'ready', 'error', 'archived');
create type public.subscription_status as enum ('active', 'trialing', 'past_due', 'canceled', 'incomplete');
create type public.credit_reason as enum (
  'signup_bonus', 'monthly_grant', 'purchase', 'ai_generation', 'ai_chat', 'build', 'refund', 'admin_adjustment'
);

-- ---------------------------------------------------------------------------
-- Helpers
-- ---------------------------------------------------------------------------
create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- ---------------------------------------------------------------------------
-- Plans (admin-configurable pricing / limits)
-- ---------------------------------------------------------------------------
create table public.plans (
  id text primary key check (id ~ '^[a-z0-9_-]{2,32}$'),
  name text not null,
  description text not null default '',
  price_monthly_cents integer not null default 0 check (price_monthly_cents >= 0),
  monthly_credits integer not null check (monthly_credits >= 0),
  max_active_projects integer not null check (max_active_projects > 0),
  features jsonb not null default '{}'::jsonb,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger plans_updated_at before update on public.plans
  for each row execute function public.set_updated_at();

insert into public.plans (id, name, description, price_monthly_cents, monthly_credits, max_active_projects, features, sort_order) values
  ('free', 'Free', 'Explore NOVA and build your first apps.', 0, 100, 3,
   '{"advanced_models": false, "code_export": false, "mobile_builds": false, "team": false, "priority": false}', 0),
  ('pro', 'Pro', 'For makers shipping real products.', 2500, 2000, 25,
   '{"advanced_models": true, "code_export": true, "mobile_builds": true, "team": false, "priority": false}', 1),
  ('business', 'Business', 'Higher limits, teams and priority processing.', 9900, 10000, 200,
   '{"advanced_models": true, "code_export": true, "mobile_builds": true, "team": true, "priority": true}', 2);

-- ---------------------------------------------------------------------------
-- Profiles
-- ---------------------------------------------------------------------------
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  email text not null,
  full_name text check (char_length(full_name) <= 120),
  avatar_url text check (char_length(avatar_url) <= 2048),
  role public.user_role not null default 'user',
  onboarded_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger profiles_updated_at before update on public.profiles
  for each row execute function public.set_updated_at();

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (
    select 1 from public.profiles p where p.id = auth.uid() and p.role = 'admin'
  );
$$;

-- ---------------------------------------------------------------------------
-- Subscriptions (written by payment webhooks via service role only)
-- ---------------------------------------------------------------------------
create table public.subscriptions (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  plan_id text not null references public.plans (id),
  status public.subscription_status not null default 'active',
  provider text,
  provider_customer_id text,
  provider_subscription_id text unique,
  current_period_start timestamptz not null default now(),
  current_period_end timestamptz,
  cancel_at_period_end boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger subscriptions_updated_at before update on public.subscriptions
  for each row execute function public.set_updated_at();

-- ---------------------------------------------------------------------------
-- Credits: balance table + immutable transaction ledger
-- ---------------------------------------------------------------------------
create table public.credit_accounts (
  user_id uuid primary key references public.profiles (id) on delete cascade,
  balance integer not null default 0 check (balance >= 0),
  lifetime_spent integer not null default 0 check (lifetime_spent >= 0),
  updated_at timestamptz not null default now()
);

create table public.credit_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles (id) on delete cascade,
  amount integer not null check (amount <> 0),
  balance_after integer not null check (balance_after >= 0),
  reason public.credit_reason not null,
  reference text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index credit_transactions_user_created_idx on public.credit_transactions (user_id, created_at desc);

-- Atomically apply a credit change. Raises if the balance would go negative.
create or replace function public.apply_credit_change(
  p_user_id uuid, p_amount integer, p_reason public.credit_reason,
  p_reference text default null, p_metadata jsonb default '{}'::jsonb
) returns integer language plpgsql security definer set search_path = '' as $$
declare
  v_balance integer;
begin
  if p_amount = 0 then
    raise exception 'credit change must be non-zero';
  end if;

  select balance into v_balance from public.credit_accounts
    where user_id = p_user_id for update;
  if not found then
    raise exception 'credit account not found for user %', p_user_id;
  end if;

  if v_balance + p_amount < 0 then
    raise exception 'insufficient_credits' using errcode = 'P0001',
      detail = format('balance=%s requested=%s', v_balance, -p_amount);
  end if;

  update public.credit_accounts
     set balance = v_balance + p_amount,
         lifetime_spent = lifetime_spent + greatest(-p_amount, 0),
         updated_at = now()
   where user_id = p_user_id;

  insert into public.credit_transactions (user_id, amount, balance_after, reason, reference, metadata)
  values (p_user_id, p_amount, v_balance + p_amount, p_reason, p_reference, coalesce(p_metadata, '{}'::jsonb));

  return v_balance + p_amount;
end $$;

revoke all on function public.apply_credit_change(uuid, integer, public.credit_reason, text, jsonb) from public, anon, authenticated;
grant execute on function public.apply_credit_change(uuid, integer, public.credit_reason, text, jsonb) to service_role;

-- ---------------------------------------------------------------------------
-- Projects
-- ---------------------------------------------------------------------------
create table public.projects (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  description text not null default '' check (char_length(description) <= 2000),
  prompt text not null default '' check (char_length(prompt) <= 8000),
  platform public.project_platform not null default 'web',
  status public.project_status not null default 'draft',
  template_id text,
  thumbnail_path text,
  current_version integer not null default 0,
  archived_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index projects_owner_updated_idx on public.projects (owner_id, updated_at desc);
create trigger projects_updated_at before update on public.projects
  for each row execute function public.set_updated_at();

-- Enforce the plan's active-project quota and immutable ownership.
create or replace function public.enforce_project_rules()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_limit integer;
  v_active integer;
begin
  if tg_op = 'UPDATE' and new.owner_id <> old.owner_id then
    raise exception 'project ownership cannot be changed';
  end if;

  if new.status = 'archived' and new.archived_at is null then
    new.archived_at = now();
  elsif new.status <> 'archived' then
    new.archived_at = null;
  end if;

  -- Only count when a project becomes (or is created as) active.
  if new.status <> 'archived' and (tg_op = 'INSERT' or old.status = 'archived') then
    select coalesce(pl.max_active_projects, 3) into v_limit
      from public.subscriptions s join public.plans pl on pl.id = s.plan_id
     where s.user_id = new.owner_id and s.status in ('active', 'trialing');
    v_limit := coalesce(v_limit, (select max_active_projects from public.plans where id = 'free'), 3);

    select count(*) into v_active from public.projects
     where owner_id = new.owner_id and status <> 'archived' and id <> new.id;

    if v_active >= v_limit then
      raise exception 'project_limit_reached' using errcode = 'P0001',
        detail = format('limit=%s', v_limit),
        hint = 'Archive a project or upgrade your plan.';
    end if;
  end if;
  return new;
end $$;

create trigger projects_enforce_rules before insert or update on public.projects
  for each row execute function public.enforce_project_rules();

-- Files of a project (current working tree).
create table public.project_files (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  path text not null check (
    char_length(path) between 1 and 512
    and path !~ '(^/|\.\./|^\.\.$|\\)'
  ),
  content text not null default '',
  size_bytes integer generated always as (octet_length(content)) stored,
  updated_at timestamptz not null default now(),
  unique (project_id, path)
);
create trigger project_files_updated_at before update on public.project_files
  for each row execute function public.set_updated_at();

-- Immutable snapshots of the whole file tree.
create table public.project_versions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  version integer not null check (version > 0),
  message text not null default '',
  files jsonb not null default '{}'::jsonb,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  unique (project_id, version)
);

create or replace function public.owns_project(p_project_id uuid)
returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.projects where id = p_project_id and owner_id = auth.uid());
$$;

-- ---------------------------------------------------------------------------
-- Audit log (security-sensitive operations)
-- ---------------------------------------------------------------------------
create table public.audit_logs (
  id bigint generated always as identity primary key,
  actor_id uuid references public.profiles (id) on delete set null,
  action text not null,
  target_type text,
  target_id text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index audit_logs_actor_idx on public.audit_logs (actor_id, created_at desc);

create or replace function public.log_project_audit()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.audit_logs (actor_id, action, target_type, target_id, metadata)
  values (
    auth.uid(),
    'project.' || lower(tg_op),
    'project',
    coalesce(new.id, old.id)::text,
    case when tg_op = 'UPDATE'
      then jsonb_build_object('status_from', old.status, 'status_to', new.status, 'name', new.name)
      else jsonb_build_object('name', coalesce(new.name, old.name)) end
  );
  return coalesce(new, old);
end $$;
create trigger projects_audit after insert or delete or update of status, name on public.projects
  for each row execute function public.log_project_audit();

-- ---------------------------------------------------------------------------
-- New user bootstrap: profile + free subscription + signup credits
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
declare
  v_credits integer;
begin
  insert into public.profiles (id, email, full_name, avatar_url)
  values (
    new.id,
    coalesce(new.email, ''),
    left(coalesce(new.raw_user_meta_data ->> 'full_name', new.raw_user_meta_data ->> 'name'), 120),
    left(new.raw_user_meta_data ->> 'avatar_url', 2048)
  );

  insert into public.subscriptions (user_id, plan_id, status) values (new.id, 'free', 'active');

  insert into public.credit_accounts (user_id, balance) values (new.id, 0);
  select monthly_credits into v_credits from public.plans where id = 'free';
  if coalesce(v_credits, 0) > 0 then
    perform public.apply_credit_change(new.id, v_credits, 'signup_bonus', 'signup');
  end if;

  insert into public.audit_logs (actor_id, action, target_type, target_id)
  values (new.id, 'user.signup', 'user', new.id::text);
  return new;
end $$;

create trigger on_auth_user_created after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- Dashboard stats for the current user
-- ---------------------------------------------------------------------------
create or replace function public.get_dashboard_stats()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'total_projects', (select count(*) from public.projects where owner_id = auth.uid()),
    'active_projects', (select count(*) from public.projects where owner_id = auth.uid() and status <> 'archived'),
    'ready_projects', (select count(*) from public.projects where owner_id = auth.uid() and status = 'ready'),
    'credit_balance', (select balance from public.credit_accounts where user_id = auth.uid()),
    'credits_spent_30d', (select coalesce(-sum(amount), 0) from public.credit_transactions
                           where user_id = auth.uid() and amount < 0 and created_at > now() - interval '30 days'),
    'plan_id', (select plan_id from public.subscriptions where user_id = auth.uid()),
    'max_active_projects', (select pl.max_active_projects from public.subscriptions s
                             join public.plans pl on pl.id = s.plan_id where s.user_id = auth.uid())
  )
  where auth.uid() is not null;
$$;
revoke all on function public.get_dashboard_stats() from public, anon;
grant execute on function public.get_dashboard_stats() to authenticated;

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------
alter table public.plans enable row level security;
alter table public.profiles enable row level security;
alter table public.subscriptions enable row level security;
alter table public.credit_accounts enable row level security;
alter table public.credit_transactions enable row level security;
alter table public.projects enable row level security;
alter table public.project_files enable row level security;
alter table public.project_versions enable row level security;
alter table public.audit_logs enable row level security;

-- plans: anyone can read active plans; admins manage.
create policy plans_read on public.plans for select to anon, authenticated
  using (is_active or public.is_admin());
create policy plans_admin_write on public.plans for all to authenticated
  using (public.is_admin()) with check (public.is_admin());

-- profiles: users read/update themselves; admins read all.
create policy profiles_select on public.profiles for select to authenticated
  using (id = auth.uid() or public.is_admin());
create policy profiles_update_self on public.profiles for update to authenticated
  using (id = auth.uid()) with check (id = auth.uid());
-- Users may only change safe columns (never role/email).
revoke update on public.profiles from authenticated, anon;
grant update (full_name, avatar_url, onboarded_at) on public.profiles to authenticated;

-- subscriptions / credits: read-only to owners (writes via service role & definer fns).
create policy subscriptions_select on public.subscriptions for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy credit_accounts_select on public.credit_accounts for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
create policy credit_transactions_select on public.credit_transactions for select to authenticated
  using (user_id = auth.uid() or public.is_admin());
revoke insert, update, delete on public.subscriptions, public.credit_accounts, public.credit_transactions
  from authenticated, anon;

-- projects: full CRUD for the owner only; admins can read.
create policy projects_select on public.projects for select to authenticated
  using (owner_id = auth.uid() or public.is_admin());
create policy projects_insert on public.projects for insert to authenticated
  with check (owner_id = auth.uid());
create policy projects_update on public.projects for update to authenticated
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());
create policy projects_delete on public.projects for delete to authenticated
  using (owner_id = auth.uid());

-- project files / versions: via project ownership.
create policy project_files_all on public.project_files for all to authenticated
  using (public.owns_project(project_id)) with check (public.owns_project(project_id));
create policy project_versions_select on public.project_versions for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy project_versions_insert on public.project_versions for insert to authenticated
  with check (public.owns_project(project_id) and created_by = auth.uid());
revoke update, delete on public.project_versions from authenticated, anon; -- immutable

-- audit logs: admins only (inserts via definer triggers).
create policy audit_logs_admin_select on public.audit_logs for select to authenticated
  using (public.is_admin());
revoke insert, update, delete on public.audit_logs from authenticated, anon;

revoke all on all tables in schema public from anon;
grant select on public.plans to anon;

-- NOVA AI — "Fikrini yaz → Uygulaman hazır olsun → Yayınla" pipeline.
--
-- Every project moves through 8 stages: idea → plan → build → preview → repair → test → package → publish.
-- Core rule: progress and success are NEVER client-writable. Only trusted server workers
-- (service role) record stage runs, builds and store submissions, and the database rejects any
-- "success" state that lacks verifiable evidence (preview check, build artifact, store receipt).

create type public.pipeline_stage as enum ('idea', 'plan', 'build', 'preview', 'repair', 'test', 'package', 'publish');
create type public.run_status as enum ('queued', 'running', 'waiting_for_user', 'succeeded', 'failed', 'canceled');
create type public.message_role as enum ('user', 'assistant', 'system');
create type public.store_provider as enum ('apple', 'google');
create type public.connection_status as enum ('pending_verification', 'verified', 'invalid', 'revoked');
create type public.build_platform as enum ('ios', 'android');
create type public.build_status as enum ('queued', 'in_progress', 'finished', 'errored', 'canceled');
create type public.submission_status as enum ('preparing', 'submitted', 'in_review', 'approved', 'rejected', 'live', 'failed');
create type public.asset_kind as enum ('icon', 'phone_screenshot', 'tablet_screenshot', 'feature_graphic');

-- ---------------------------------------------------------------------------
-- Projects: archiving is separate from status; stage/status are server-managed
-- ---------------------------------------------------------------------------
update public.projects set archived_at = coalesce(archived_at, now()), status = 'draft' where status = 'archived';
alter table public.projects add constraint projects_status_not_archived check (status <> 'archived');
alter table public.projects add column stage public.pipeline_stage not null default 'idea';
create index projects_owner_active_idx on public.projects (owner_id) where archived_at is null;

-- SECURITY INVOKER so current_user reflects the caller (authenticated vs service_role).
create or replace function public.enforce_project_rules()
returns trigger language plpgsql security invoker set search_path = '' as $$
declare
  v_limit integer;
  v_active integer;
  v_is_client boolean := current_user in ('authenticated', 'anon');
begin
  if tg_op = 'UPDATE' and new.owner_id <> old.owner_id then
    raise exception 'project ownership cannot be changed';
  end if;

  if v_is_client then
    if tg_op = 'INSERT' then
      new.status := 'draft';
      new.stage := 'idea';
      new.current_version := 0;
    elsif new.status is distinct from old.status
       or new.stage is distinct from old.stage
       or new.current_version is distinct from old.current_version then
      raise exception 'pipeline_state_is_server_managed' using errcode = '42501';
    end if;
  end if;

  -- Quota applies when a project is created active or restored from the archive.
  if new.archived_at is null and (tg_op = 'INSERT' or old.archived_at is not null) then
    select pl.max_active_projects into v_limit
      from public.subscriptions s join public.plans pl on pl.id = s.plan_id
     where s.user_id = new.owner_id and s.status in ('active', 'trialing');
    v_limit := coalesce(v_limit, (select max_active_projects from public.plans where id = 'free'), 3);

    select count(*) into v_active from public.projects
     where owner_id = new.owner_id and archived_at is null and id <> new.id;

    if v_active >= v_limit then
      raise exception 'project_limit_reached' using errcode = 'P0001',
        detail = format('limit=%s', v_limit), hint = 'Archive a project or upgrade your plan.';
    end if;
  end if;
  return new;
end $$;

-- Audit: archive/restore and stage changes are audited too.
drop trigger projects_audit on public.projects;
create or replace function public.log_project_audit()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.audit_logs (actor_id, action, target_type, target_id, metadata)
  values (
    auth.uid(),
    'project.' || lower(tg_op),
    'project',
    coalesce(new.id, old.id)::text,
    case when tg_op = 'UPDATE' then jsonb_build_object(
      'status_from', old.status, 'status_to', new.status,
      'stage_from', old.stage, 'stage_to', new.stage,
      'archived', new.archived_at is not null, 'name', new.name)
    else jsonb_build_object('name', coalesce(new.name, old.name)) end
  );
  return coalesce(new, old);
end $$;
create trigger projects_audit after insert or delete or update of status, stage, name, archived_at on public.projects
  for each row execute function public.log_project_audit();

-- ---------------------------------------------------------------------------
-- Conversation: users talk to the AI instead of writing code
-- ---------------------------------------------------------------------------
create table public.project_messages (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  role public.message_role not null,
  content text not null check (char_length(content) between 1 and 20000),
  stage public.pipeline_stage,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index project_messages_project_idx on public.project_messages (project_id, created_at);

-- The idea is the first message of every conversation.
create or replace function public.seed_project_conversation()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  if char_length(trim(new.prompt)) > 0 then
    insert into public.project_messages (project_id, role, content, stage)
    values (new.id, 'user', new.prompt, 'idea');
  end if;
  return new;
end $$;
create trigger projects_seed_conversation after insert on public.projects
  for each row execute function public.seed_project_conversation();

-- ---------------------------------------------------------------------------
-- PLAN: AI-produced specification + clarifying questions, approved by the user
-- ---------------------------------------------------------------------------
create table public.project_plans (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  version integer not null check (version > 0),
  summary text not null default '',
  spec jsonb not null default '{}'::jsonb,       -- screens, features, data model, auth, platforms, architecture
  questions jsonb not null default '[]'::jsonb,  -- [{id, question, answer}]
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  unique (project_id, version)
);

create or replace function public.approve_project_plan(p_plan_id uuid)
returns timestamptz language plpgsql security definer set search_path = '' as $$
declare
  v_project uuid;
  v_at timestamptz := now();
begin
  select project_id into v_project from public.project_plans where id = p_plan_id;
  if v_project is null or not exists (
    select 1 from public.projects where id = v_project and owner_id = auth.uid()
  ) then
    raise exception 'plan not found' using errcode = '42501';
  end if;
  update public.project_plans set approved_at = coalesce(approved_at, v_at) where id = p_plan_id;
  insert into public.audit_logs (actor_id, action, target_type, target_id)
  values (auth.uid(), 'plan.approve', 'project_plan', p_plan_id::text);
  return v_at;
end $$;
revoke all on function public.approve_project_plan(uuid) from public, anon;
grant execute on function public.approve_project_plan(uuid) to authenticated;

-- ---------------------------------------------------------------------------
-- Stage runs: the ONLY source of truth for progress shown to users
-- ---------------------------------------------------------------------------
create table public.pipeline_runs (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  stage public.pipeline_stage not null,
  attempt integer not null default 1 check (attempt > 0),
  status public.run_status not null default 'queued',
  summary text not null default '',
  error text,
  -- Machine-verifiable proof, e.g. {"preview_url":..., "http_status":200} or {"tests_passed":12,"tests_failed":0}
  evidence jsonb not null default '{}'::jsonb,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  constraint pipeline_runs_success_needs_evidence
    check (status <> 'succeeded' or (finished_at is not null and evidence <> '{}'::jsonb)),
  constraint pipeline_runs_failure_needs_error
    check (status <> 'failed' or (finished_at is not null and error is not null))
);
create index pipeline_runs_project_idx on public.pipeline_runs (project_id, created_at desc);

-- ---------------------------------------------------------------------------
-- PUBLISH: developer accounts, app identity & metadata, assets, builds, submissions
-- ---------------------------------------------------------------------------
create table public.store_connections (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles (id) on delete cascade,
  provider public.store_provider not null,
  account_label text check (char_length(account_label) <= 120),
  account_id text check (char_length(account_id) <= 120),   -- Apple Team ID / Play developer account
  credential_secret_id uuid,                                -- Supabase Vault id; the secret never lives here
  status public.connection_status not null default 'pending_verification',
  verified_at timestamptz,
  last_error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (owner_id, provider),
  constraint store_connections_verified_needs_time check (status <> 'verified' or verified_at is not null)
);
create trigger store_connections_updated_at before update on public.store_connections
  for each row execute function public.set_updated_at();

create table public.app_configs (
  project_id uuid primary key references public.projects (id) on delete cascade,
  app_name text not null default '' check (char_length(app_name) <= 30),
  ios_bundle_id text check (ios_bundle_id ~ '^[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$' and char_length(ios_bundle_id) <= 155),
  android_package text check (android_package ~ '^[a-zA-Z][a-zA-Z0-9_]*(\.[a-zA-Z][a-zA-Z0-9_]*)+$' and char_length(android_package) <= 150),
  version_name text not null default '1.0.0' check (version_name ~ '^\d{1,4}\.\d{1,4}\.\d{1,4}$'),
  build_number integer not null default 1 check (build_number > 0),
  ios_signing_status text not null default 'not_configured'
    check (ios_signing_status in ('not_configured', 'managed', 'ready', 'invalid')),
  android_signing_status text not null default 'not_configured'
    check (android_signing_status in ('not_configured', 'managed', 'ready', 'invalid')),
  subtitle text check (char_length(subtitle) <= 30),                 -- App Store
  short_description text check (char_length(short_description) <= 80),  -- Google Play
  description text check (char_length(description) <= 4000),
  keywords text check (char_length(keywords) <= 100),                -- App Store
  promotional_text text check (char_length(promotional_text) <= 170),
  release_notes text check (char_length(release_notes) <= 4000),
  category text check (char_length(category) <= 50),
  support_url text check (support_url ~ '^https://' and char_length(support_url) <= 2048),
  privacy_policy_url text check (privacy_policy_url ~ '^https://' and char_length(privacy_policy_url) <= 2048),
  updated_at timestamptz not null default now()
);
create trigger app_configs_updated_at before update on public.app_configs
  for each row execute function public.set_updated_at();

create table public.store_assets (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  kind public.asset_kind not null,
  storage_path text not null unique check (storage_path !~ '(\.\.|^/)'),
  width integer not null check (width > 0),
  height integer not null check (height > 0),
  content_type text not null check (content_type in ('image/png', 'image/jpeg')),
  created_at timestamptz not null default now(),
  constraint store_assets_icon_size check (kind <> 'icon' or (width = 1024 and height = 1024))
);
create index store_assets_project_idx on public.store_assets (project_id, kind);

create table public.mobile_builds (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  platform public.build_platform not null,
  provider text not null default 'eas',
  status public.build_status not null default 'queued',
  version_name text not null,
  build_number integer not null check (build_number > 0),
  external_build_id text,
  artifact_url text,
  logs_url text,
  error text,
  started_at timestamptz,
  finished_at timestamptz,
  created_at timestamptz not null default now(),
  constraint mobile_builds_finished_needs_artifact
    check (status <> 'finished' or (external_build_id is not null and artifact_url is not null and finished_at is not null)),
  constraint mobile_builds_errored_needs_error check (status <> 'errored' or error is not null)
);
create index mobile_builds_project_idx on public.mobile_builds (project_id, created_at desc);

create table public.store_submissions (
  id uuid primary key default gen_random_uuid(),
  project_id uuid not null references public.projects (id) on delete cascade,
  build_id uuid not null references public.mobile_builds (id) on delete restrict,
  store public.store_provider not null,
  track text not null check (track in ('testflight', 'app_store', 'internal', 'closed', 'production')),
  status public.submission_status not null default 'preparing',
  external_submission_id text,
  store_url text,
  last_status_raw jsonb,
  status_checked_at timestamptz,
  verified_at timestamptz,
  error text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Anything past "preparing" must carry the store's own submission id.
  constraint store_submissions_needs_receipt
    check (status in ('preparing', 'failed') or external_submission_id is not null),
  -- "Live" only after we verified the listing ourselves.
  constraint store_submissions_live_is_verified
    check (status <> 'live' or (verified_at is not null and store_url is not null and status_checked_at is not null)),
  constraint store_submissions_failed_needs_error check (status <> 'failed' or error is not null)
);
create trigger store_submissions_updated_at before update on public.store_submissions
  for each row execute function public.set_updated_at();

-- A submission must reference a finished build of the same project and matching platform.
create or replace function public.check_submission_build()
returns trigger language plpgsql set search_path = '' as $$
declare
  b record;
begin
  select project_id, platform, status into b from public.mobile_builds where id = new.build_id;
  if b.project_id is distinct from new.project_id then
    raise exception 'build belongs to another project';
  end if;
  if b.status <> 'finished' then
    raise exception 'build_not_finished' using errcode = 'P0001';
  end if;
  if (new.store = 'apple' and b.platform <> 'ios') or (new.store = 'google' and b.platform <> 'android') then
    raise exception 'build platform does not match store';
  end if;
  if (new.store = 'apple' and new.track not in ('testflight', 'app_store'))
     or (new.store = 'google' and new.track not in ('internal', 'closed', 'production')) then
    raise exception 'track does not match store';
  end if;
  return new;
end $$;
create trigger store_submissions_check_build before insert or update of build_id, store, track on public.store_submissions
  for each row execute function public.check_submission_build();

-- ---------------------------------------------------------------------------
-- RLS
-- ---------------------------------------------------------------------------
alter table public.project_messages enable row level security;
alter table public.project_plans enable row level security;
alter table public.pipeline_runs enable row level security;
alter table public.store_connections enable row level security;
alter table public.app_configs enable row level security;
alter table public.store_assets enable row level security;
alter table public.mobile_builds enable row level security;
alter table public.store_submissions enable row level security;

create policy project_messages_select on public.project_messages for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy project_messages_insert_user on public.project_messages for insert to authenticated
  with check (public.owns_project(project_id) and role = 'user');
revoke update, delete on public.project_messages from authenticated, anon;

create policy project_plans_select on public.project_plans for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy pipeline_runs_select on public.pipeline_runs for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy mobile_builds_select on public.mobile_builds for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy store_submissions_select on public.store_submissions for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
revoke insert, update, delete on public.project_plans, public.pipeline_runs, public.mobile_builds,
  public.store_submissions, public.store_connections, public.store_assets from authenticated, anon;

create policy store_connections_select on public.store_connections for select to authenticated
  using (owner_id = auth.uid());
-- The vault reference is never readable by clients.
revoke select on public.store_connections from authenticated, anon;
grant select (id, owner_id, provider, account_label, account_id, status, verified_at, last_error, created_at, updated_at)
  on public.store_connections to authenticated;

create policy app_configs_select on public.app_configs for select to authenticated
  using (public.owns_project(project_id) or public.is_admin());
create policy app_configs_insert on public.app_configs for insert to authenticated
  with check (public.owns_project(project_id));
create policy app_configs_update on public.app_configs for update to authenticated
  using (public.owns_project(project_id)) with check (public.owns_project(project_id));
-- Users edit identity & metadata; signing state and build numbers are managed by the build service.
revoke insert, update on public.app_configs from authenticated, anon;
grant insert (project_id, app_name, ios_bundle_id, android_package, version_name, subtitle, short_description,
  description, keywords, promotional_text, release_notes, category, support_url, privacy_policy_url)
  on public.app_configs to authenticated;
grant update (app_name, ios_bundle_id, android_package, version_name, subtitle, short_description,
  description, keywords, promotional_text, release_notes, category, support_url, privacy_policy_url)
  on public.app_configs to authenticated;

-- Assets are registered by the server after it validated the uploaded image; users may delete their own.
create policy store_assets_select on public.store_assets for select to authenticated
  using (public.owns_project(project_id));
create policy store_assets_delete on public.store_assets for delete to authenticated
  using (public.owns_project(project_id));
grant delete on public.store_assets to authenticated;

revoke all on public.project_messages, public.project_plans, public.pipeline_runs, public.store_connections,
  public.app_configs, public.store_assets, public.mobile_builds, public.store_submissions from anon;

-- Dashboard stats (defined last: references store_submissions)
create or replace function public.get_dashboard_stats()
returns jsonb language sql stable security definer set search_path = '' as $$
  select jsonb_build_object(
    'total_projects', (select count(*) from public.projects where owner_id = auth.uid()),
    'active_projects', (select count(*) from public.projects where owner_id = auth.uid() and archived_at is null),
    'ready_projects', (select count(*) from public.projects where owner_id = auth.uid() and archived_at is null and status = 'ready'),
    'published_apps', (select count(distinct project_id) from public.store_submissions s
                        join public.projects p on p.id = s.project_id
                        where p.owner_id = auth.uid() and s.status = 'live'),
    'credit_balance', (select balance from public.credit_accounts where user_id = auth.uid()),
    'credits_spent_30d', (select coalesce(-sum(amount), 0) from public.credit_transactions
                           where user_id = auth.uid() and amount < 0 and created_at > now() - interval '30 days'),
    'plan_id', (select plan_id from public.subscriptions where user_id = auth.uid()),
    'max_active_projects', (select pl.max_active_projects from public.subscriptions s
                             join public.plans pl on pl.id = s.plan_id where s.user_id = auth.uid())
  )
  where auth.uid() is not null;
$$;

-- Every project gets an app identity row up front (name prefilled) so publishing never starts from a blank form.
create or replace function public.seed_app_config()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.app_configs (project_id, app_name) values (new.id, left(new.name, 30))
  on conflict (project_id) do nothing;
  return new;
end $$;
create trigger projects_seed_app_config after insert on public.projects
  for each row execute function public.seed_app_config();
insert into public.app_configs (project_id, app_name)
  select id, left(name, 30) from public.projects on conflict (project_id) do nothing;

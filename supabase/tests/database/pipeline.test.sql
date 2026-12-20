begin;
create extension if not exists pgtap with schema extensions;
select plan(33);

insert into auth.users (id, email, aud, role) values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@example.com', 'authenticated', 'authenticated');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

-- IDEA: clients can create a project but cannot claim progress.
insert into public.projects (id, owner_id, name, prompt, status, stage)
values ('aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Emlak', 'Emlak ilanları uygulaması', 'ready', 'publish');
select is((select status::text from public.projects where id = 'aaaaaaaa-0000-0000-0000-000000000001'), 'draft', 'client cannot create a project as ready');
select is((select stage::text from public.projects where id = 'aaaaaaaa-0000-0000-0000-000000000001'), 'idea', 'new projects start at the idea stage');
select throws_ok($$ update public.projects set status = 'ready' where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$, '42501', 'pipeline_state_is_server_managed', 'client cannot mark project ready');
select throws_ok($$ update public.projects set stage = 'publish' where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$, '42501', 'pipeline_state_is_server_managed', 'client cannot skip stages');
select lives_ok($$ update public.projects set name = 'Emlakçım' where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$, 'client can rename');

-- Conversation
select is((select content from public.project_messages where project_id = 'aaaaaaaa-0000-0000-0000-000000000001' and role = 'user'), 'Emlak ilanları uygulaması', 'idea seeds the conversation');
select lives_ok($$ insert into public.project_messages (project_id, role, content) values ('aaaaaaaa-0000-0000-0000-000000000001', 'user', 'Koyu tema olsun') $$, 'owner can send messages');
select throws_ok($$ insert into public.project_messages (project_id, role, content) values ('aaaaaaaa-0000-0000-0000-000000000001', 'assistant', 'Fake AI reply') $$, '42501', null, 'client cannot forge AI messages');

-- Server-managed records
select throws_ok($$ insert into public.pipeline_runs (project_id, stage, status) values ('aaaaaaaa-0000-0000-0000-000000000001', 'build', 'running') $$, '42501', null, 'client cannot write pipeline runs');
select throws_ok($$ insert into public.project_plans (project_id, version) values ('aaaaaaaa-0000-0000-0000-000000000001', 1) $$, '42501', null, 'client cannot write plans');
select throws_ok($$ insert into public.mobile_builds (project_id, platform, version_name, build_number) values ('aaaaaaaa-0000-0000-0000-000000000001', 'ios', '1.0.0', 1) $$, '42501', null, 'client cannot create builds');
select throws_ok($$ insert into public.store_connections (owner_id, provider) values ('11111111-1111-1111-1111-111111111111', 'apple') $$, '42501', null, 'client cannot fake a store connection');

-- App identity & metadata
select is((select app_name from public.app_configs where project_id = 'aaaaaaaa-0000-0000-0000-000000000001'), 'Emlak', 'app identity is created with the project');
select lives_ok($$ update public.app_configs set app_name = 'Emlakçım', ios_bundle_id = 'com.nova.emlakcim', android_package = 'com.nova.emlakcim' where project_id = 'aaaaaaaa-0000-0000-0000-000000000001' $$, 'owner can set app identity');
select throws_ok($$ update public.app_configs set ios_bundle_id = 'not valid!' $$, '23514', null, 'invalid bundle id rejected');
select throws_ok($$ update public.app_configs set keywords = repeat('k', 101) $$, '23514', null, 'App Store keyword limit enforced');
select throws_ok($$ update public.app_configs set short_description = repeat('s', 81) $$, '23514', null, 'Google Play short description limit enforced');
select throws_ok($$ update public.app_configs set privacy_policy_url = 'http://insecure.example' $$, '23514', null, 'privacy policy must be https');
select throws_ok($$ update public.app_configs set ios_signing_status = 'ready' $$, '42501', null, 'client cannot claim signing is ready');
select throws_ok($$ update public.app_configs set build_number = 99 $$, '42501', null, 'build numbers are server-managed');

-- Bob sees nothing of Alice's
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is((select count(*)::int from public.project_messages), 0, 'bob cannot read alice conversation');
select is((select count(*)::int from public.app_configs), 0, 'bob cannot read alice app config');
select throws_ok($$ insert into public.project_messages (project_id, role, content) values ('aaaaaaaa-0000-0000-0000-000000000001', 'user', 'hi') $$, '42501', null, 'bob cannot post into alice project');

-- Trusted server (service role) paths
reset role;
set local role service_role;
insert into public.project_plans (id, project_id, version, summary) values ('bbbbbbbb-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 1, 'Plan');
select throws_ok($$ insert into public.pipeline_runs (project_id, stage, status, finished_at) values ('aaaaaaaa-0000-0000-0000-000000000001', 'preview', 'succeeded', now()) $$, '23514', null, 'success without evidence is rejected');
select lives_ok($$ insert into public.pipeline_runs (project_id, stage, status, finished_at, evidence) values ('aaaaaaaa-0000-0000-0000-000000000001', 'preview', 'succeeded', now(), '{"preview_url":"https://p.example","http_status":200}') $$, 'success with evidence is accepted');
select lives_ok($$ update public.projects set stage = 'test', status = 'ready' where id = 'aaaaaaaa-0000-0000-0000-000000000001' $$, 'server can advance stages');
insert into public.mobile_builds (id, project_id, platform, version_name, build_number, status)
values ('cccccccc-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-000000000001', 'ios', '1.0.0', 1, 'in_progress');
select throws_ok($$ update public.mobile_builds set status = 'finished', finished_at = now() where id = 'cccccccc-0000-0000-0000-000000000001' $$, '23514', null, 'build cannot finish without an artifact');
select throws_ok($$ insert into public.store_submissions (project_id, build_id, store, track) values ('aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'apple', 'testflight') $$, 'P0001', 'build_not_finished', 'cannot submit an unfinished build');
update public.mobile_builds set status = 'finished', finished_at = now(), external_build_id = 'eas-1', artifact_url = 'https://expo.dev/a.ipa' where id = 'cccccccc-0000-0000-0000-000000000001';
select throws_ok($$ insert into public.store_submissions (project_id, build_id, store, track) values ('aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'google', 'production') $$, 'P0001', 'build platform does not match store', 'iOS build cannot go to Google Play');
select throws_ok($$ insert into public.store_submissions (project_id, build_id, store, track, status) values ('aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'apple', 'app_store', 'submitted') $$, '23514', null, 'submitted requires a store receipt id');
select throws_ok($$ insert into public.store_submissions (project_id, build_id, store, track, status, external_submission_id) values ('aaaaaaaa-0000-0000-0000-000000000001', 'cccccccc-0000-0000-0000-000000000001', 'apple', 'app_store', 'live', 'asc-1') $$, '23514', null, 'live requires verification');

-- Plan approval by the owner only
reset role;
set local role authenticated;
select throws_ok($$ select public.approve_project_plan('bbbbbbbb-0000-0000-0000-000000000001') $$, '42501', 'plan not found', 'bob cannot approve alice plan');
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select lives_ok($$ select public.approve_project_plan('bbbbbbbb-0000-0000-0000-000000000001') $$, 'owner approves plan');

select * from finish();
rollback;

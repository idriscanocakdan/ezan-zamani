begin;
create extension if not exists pgtap with schema extensions;
select plan(24);

-- Two users created through auth.users so the signup trigger runs.
insert into auth.users (id, email, raw_user_meta_data, aud, role)
values
  ('11111111-1111-1111-1111-111111111111', 'alice@example.com', '{"full_name":"Alice"}', 'authenticated', 'authenticated'),
  ('22222222-2222-2222-2222-222222222222', 'bob@example.com', '{}', 'authenticated', 'authenticated');

-- Signup bootstrap
select is((select full_name from public.profiles where id = '11111111-1111-1111-1111-111111111111'), 'Alice', 'profile created from metadata');
select is((select plan_id from public.subscriptions where user_id = '11111111-1111-1111-1111-111111111111'), 'free', 'free subscription created');
select is((select balance from public.credit_accounts where user_id = '11111111-1111-1111-1111-111111111111'), 100, 'signup credits granted');
select is((select count(*)::int from public.credit_transactions where user_id = '11111111-1111-1111-1111-111111111111' and reason = 'signup_bonus'), 1, 'signup ledger entry written');

-- Act as Alice
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

select lives_ok($$ insert into public.projects (id, owner_id, name) values ('aaaaaaaa-0000-0000-0000-000000000001', '11111111-1111-1111-1111-111111111111', 'Alice App') $$, 'owner can create project');
select throws_ok($$ insert into public.projects (owner_id, name) values ('22222222-2222-2222-2222-222222222222', 'Spoof') $$, '42501', null, 'cannot create project for another user');
select lives_ok($$ insert into public.project_files (project_id, path, content) values ('aaaaaaaa-0000-0000-0000-000000000001', 'src/App.tsx', 'export default 1') $$, 'owner can add files');
select throws_ok($$ insert into public.project_files (project_id, path) values ('aaaaaaaa-0000-0000-0000-000000000001', '../etc/passwd') $$, '23514', null, 'path traversal rejected');
select throws_ok($$ update public.profiles set role = 'admin' where id = '11111111-1111-1111-1111-111111111111' $$, '42501', null, 'cannot self-promote to admin');
select lives_ok($$ update public.profiles set full_name = 'Alice B' where id = '11111111-1111-1111-1111-111111111111' $$, 'can update own name');
select throws_ok($$ update public.credit_accounts set balance = 999999 $$, '42501', null, 'cannot modify own credit balance');
select throws_ok($$ insert into public.credit_transactions (user_id, amount, balance_after, reason) values ('11111111-1111-1111-1111-111111111111', 500, 600, 'purchase') $$, '42501', null, 'cannot forge credit transactions');
select throws_ok($$ select public.apply_credit_change('11111111-1111-1111-1111-111111111111', 1000, 'purchase') $$, '42501', null, 'cannot call apply_credit_change');
select is((public.get_dashboard_stats() ->> 'active_projects')::int, 1, 'dashboard stats counts own projects');

-- Project quota: free plan allows 3 active projects
insert into public.projects (owner_id, name) values ('11111111-1111-1111-1111-111111111111', 'P2'), ('11111111-1111-1111-1111-111111111111', 'P3');
select throws_ok($$ insert into public.projects (owner_id, name) values ('11111111-1111-1111-1111-111111111111', 'P4') $$, 'P0001', 'project_limit_reached', 'active project quota enforced');
update public.projects set archived_at = now() where name = 'P3';
select is((select status::text from public.projects where name = 'P3'), 'draft', 'archiving keeps pipeline status');
select lives_ok($$ insert into public.projects (owner_id, name) values ('11111111-1111-1111-1111-111111111111', 'P4') $$, 'archiving frees a slot');
select throws_ok($$ update public.projects set archived_at = null where name = 'P3' $$, 'P0001', 'project_limit_reached', 'unarchive respects quota');

-- Act as Bob
select set_config('request.jwt.claims', '{"sub":"22222222-2222-2222-2222-222222222222","role":"authenticated"}', true);
select is((select count(*)::int from public.projects), 0, 'bob cannot see alice projects');
select is((select count(*)::int from public.project_files), 0, 'bob cannot see alice files');
select is((select count(*)::int from public.profiles), 1, 'bob sees only his profile');
update public.projects set name = 'hacked' where id = 'aaaaaaaa-0000-0000-0000-000000000001';
delete from public.projects where id = 'aaaaaaaa-0000-0000-0000-000000000001';
reset role;
select is((select name from public.projects where id = 'aaaaaaaa-0000-0000-0000-000000000001'), 'Alice App', 'bob cannot update or delete alice project');

-- Service role path for credits
select throws_ok($$ select public.apply_credit_change('11111111-1111-1111-1111-111111111111', -1000, 'ai_generation') $$, 'P0001', 'insufficient_credits', 'cannot overspend');
select is(public.apply_credit_change('11111111-1111-1111-1111-111111111111', -10, 'ai_generation', 'test'), 90, 'spend updates balance');

select * from finish();
rollback;

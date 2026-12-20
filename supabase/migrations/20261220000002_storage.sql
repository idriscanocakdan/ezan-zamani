-- Private bucket for project assets (thumbnails, uploaded images, exports).
-- Object keys must start with the owner's user id: "<uid>/<project-id>/<file>".
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('project-assets', 'project-assets', false, 10485760,
        array['image/png', 'image/jpeg', 'image/webp', 'image/svg+xml', 'image/gif', 'application/zip'])
on conflict (id) do nothing;

create policy "project assets: owner read" on storage.objects for select to authenticated
  using (bucket_id = 'project-assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "project assets: owner insert" on storage.objects for insert to authenticated
  with check (bucket_id = 'project-assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "project assets: owner update" on storage.objects for update to authenticated
  using (bucket_id = 'project-assets' and (storage.foldername(name))[1] = auth.uid()::text);
create policy "project assets: owner delete" on storage.objects for delete to authenticated
  using (bucket_id = 'project-assets' and (storage.foldername(name))[1] = auth.uid()::text);

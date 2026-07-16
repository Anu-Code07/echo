-- Create echo-posts storage bucket (required for feed/story/avatar uploads).
-- Run this in Supabase SQL Editor if uploads fail with "bucket not found".

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'echo-posts',
  'echo-posts',
  true,
  52428800,
  array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif',
    'video/mp4',
    'video/quicktime',
    'audio/mp4',
    'audio/m4a',
    'audio/aac',
    'audio/mpeg'
  ]
)
on conflict (id) do update
set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Upload: users write only inside their own folder ({user_id}/...)
drop policy if exists "echo posts upload" on storage.objects;
create policy "echo posts upload"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'echo-posts'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Read for signed-in users
drop policy if exists "echo posts read" on storage.objects;
create policy "echo posts read"
  on storage.objects
  for select
  to authenticated
  using (bucket_id = 'echo-posts');

-- Public read (bucket is public — feed media URLs work without auth)
drop policy if exists "echo posts public read" on storage.objects;
create policy "echo posts public read"
  on storage.objects
  for select
  to anon
  using (bucket_id = 'echo-posts');

-- Upsert/replace requires update on own folder
drop policy if exists "echo posts update" on storage.objects;
create policy "echo posts update"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'echo-posts'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'echo-posts'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

-- Delete own files
drop policy if exists "echo posts delete" on storage.objects;
create policy "echo posts delete"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'echo-posts'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

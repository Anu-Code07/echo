-- Instagram-style ephemeral stories (separate from feed posts)

create table if not exists public.stories (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  type public.post_type not null,
  storage_path text not null,
  media_type text not null,
  caption text not null default '',
  created_at timestamptz not null default timezone('utc', now()),
  expires_at timestamptz not null default timezone('utc', now()) + interval '24 hours'
);

create index if not exists stories_author_active_idx
  on public.stories (author_id, expires_at desc);

alter table public.stories enable row level security;

drop policy if exists "stories are readable by authenticated" on public.stories;
create policy "stories are readable by authenticated"
  on public.stories
  for select
  to authenticated
  using (expires_at > timezone('utc', now()));

drop policy if exists "users insert own stories" on public.stories;
create policy "users insert own stories"
  on public.stories
  for insert
  to authenticated
  with check (author_id = (select auth.uid()));

drop policy if exists "users delete own stories" on public.stories;
create policy "users delete own stories"
  on public.stories
  for delete
  to authenticated
  using (author_id = (select auth.uid()));

notify pgrst, 'reload schema';

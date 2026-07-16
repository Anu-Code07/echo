-- Echo MVP: adapt existing postcard/orbit project
create extension if not exists vector;
create extension if not exists postgis;

alter table public.profiles
  add column if not exists username text,
  add column if not exists display_name text not null default '',
  add column if not exists bio text not null default '',
  add column if not exists memory_count integer not null default 0,
  add column if not exists countries_visited integer not null default 0,
  add column if not exists cities_visited integer not null default 0,
  add column if not exists settings jsonb not null default '{}'::jsonb,
  add column if not exists updated_at timestamptz not null default timezone('utc', now());

update public.profiles
set
  display_name = coalesce(nullif(display_name, ''), nullif(full_name, ''), split_part(coalesce(email, ''), '@', 1), 'You'),
  username = coalesce(username, split_part(coalesce(email, ''), '@', 1))
where display_name = '' or username is null;

do $$ begin
  create type public.post_type as enum ('photo', 'video', 'text', 'voice', 'album', 'location');
exception when duplicate_object then null;
end $$;

do $$ begin
  create type public.post_status as enum ('uploading', 'active', 'archived');
exception when duplicate_object then null;
end $$;

create table if not exists public.circles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  slug text not null,
  color_hex text,
  created_at timestamptz not null default timezone('utc', now()),
  unique (owner_id, slug)
);

create table if not exists public.posts (
  id uuid primary key default gen_random_uuid(),
  author_id uuid not null references public.profiles(id) on delete cascade,
  type public.post_type not null,
  status public.post_status not null default 'uploading',
  caption text not null default '',
  mood text,
  weather jsonb,
  location geography(point, 4326),
  location_name text,
  created_at timestamptz not null default timezone('utc', now()),
  expires_at timestamptz not null default timezone('utc', now()) + interval '24 hours',
  archived_at timestamptz
);

create table if not exists public.post_media (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  storage_path text not null,
  media_type text not null,
  width integer,
  height integer,
  duration_ms integer,
  sort_order smallint not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.post_circles (
  post_id uuid not null references public.posts(id) on delete cascade,
  circle_id uuid not null references public.circles(id) on delete cascade,
  primary key (post_id, circle_id)
);

create table if not exists public.albums (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  cover_storage_path text,
  narrative text,
  start_date date,
  end_date date,
  memory_count integer not null default 0,
  ai_generated boolean not null default true,
  event_type text,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.memories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  source_post_id uuid references public.posts(id) on delete set null,
  album_id uuid references public.albums(id) on delete set null,
  type public.post_type not null,
  caption text not null default '',
  mood text,
  location geography(point, 4326),
  location_name text,
  ocr_text text,
  ai_tags text[] not null default '{}',
  is_private boolean not null default false,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.memory_media (
  id uuid primary key default gen_random_uuid(),
  memory_id uuid not null references public.memories(id) on delete cascade,
  storage_path text not null,
  media_type text not null,
  width integer,
  height integer,
  duration_ms integer,
  sort_order smallint not null default 0,
  created_at timestamptz not null default timezone('utc', now())
);

create table if not exists public.reactions (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  emoji text not null,
  created_at timestamptz not null default timezone('utc', now()),
  unique (post_id, author_id, emoji)
);

create index if not exists posts_author_created_idx on public.posts (author_id, created_at desc);
create index if not exists posts_expiry_active_idx on public.posts (expires_at) where status = 'active';
create index if not exists memories_user_created_idx on public.memories (user_id, created_at desc);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text;
  v_username text;
begin
  v_name := coalesce(
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'name',
    new.raw_user_meta_data->>'display_name',
    split_part(coalesce(new.email, ''), '@', 1),
    'You'
  );
  v_username := coalesce(
    new.raw_user_meta_data->>'username',
    split_part(coalesce(new.email, ''), '@', 1)
  );

  insert into public.profiles (id, email, full_name, avatar_url, username, display_name)
  values (
    new.id,
    new.email,
    coalesce(new.raw_user_meta_data->>'full_name', new.raw_user_meta_data->>'name', ''),
    new.raw_user_meta_data->>'avatar_url',
    v_username,
    v_name
  )
  on conflict (id) do update set
    email = coalesce(excluded.email, profiles.email),
    full_name = coalesce(nullif(excluded.full_name, ''), profiles.full_name),
    avatar_url = coalesce(excluded.avatar_url, profiles.avatar_url),
    display_name = coalesce(nullif(excluded.display_name, ''), profiles.display_name),
    username = coalesce(excluded.username, profiles.username);

  insert into public.circles (owner_id, name, slug, color_hex)
  select new.id, c.name, c.slug, c.color_hex
  from (values
    ('Family', 'family', '#FFE566'),
    ('Close Friends', 'close-friends', '#FFB8D0'),
    ('Friends', 'friends', '#7EC8FF'),
    ('Work', 'work', '#C8F0A0'),
    ('Public', 'public', '#B8F06A')
  ) as c(name, slug, color_hex)
  on conflict (owner_id, slug) do nothing;

  return new;
end;
$$;

insert into public.circles (owner_id, name, slug, color_hex)
select p.id, c.name, c.slug, c.color_hex
from public.profiles p
cross join (values
  ('Family', 'family', '#FFE566'),
  ('Close Friends', 'close-friends', '#FFB8D0'),
  ('Friends', 'friends', '#7EC8FF'),
  ('Work', 'work', '#C8F0A0'),
  ('Public', 'public', '#B8F06A')
) as c(name, slug, color_hex)
on conflict (owner_id, slug) do nothing;

create or replace function public.archive_expired_posts()
returns integer
language plpgsql
security definer
set search_path = public
as $$
declare
  v_count integer := 0;
  r record;
  v_memory_id uuid;
begin
  for r in
    select p.* from public.posts p
    where p.status = 'active' and p.expires_at <= timezone('utc', now())
  loop
    insert into public.memories (user_id, source_post_id, type, caption, mood, location, location_name)
    values (r.author_id, r.id, r.type, r.caption, r.mood, r.location, r.location_name)
    returning id into v_memory_id;

    insert into public.memory_media (memory_id, storage_path, media_type, width, height, duration_ms, sort_order)
    select v_memory_id, pm.storage_path, pm.media_type, pm.width, pm.height, pm.duration_ms, pm.sort_order
    from public.post_media pm where pm.post_id = r.id;

    update public.profiles set memory_count = memory_count + 1 where id = r.author_id;
    update public.posts set status = 'archived', archived_at = timezone('utc', now()) where id = r.id;
    v_count := v_count + 1;
  end loop;
  return v_count;
end;
$$;

alter table public.circles enable row level security;
alter table public.posts enable row level security;
alter table public.post_media enable row level security;
alter table public.post_circles enable row level security;
alter table public.memories enable row level security;
alter table public.memory_media enable row level security;
alter table public.albums enable row level security;
alter table public.reactions enable row level security;

drop policy if exists "echo profiles readable" on public.profiles;
create policy "echo profiles readable" on public.profiles for select to authenticated using (true);

drop policy if exists "owners can read their circles" on public.circles;
create policy "owners can read their circles" on public.circles for select to authenticated using (owner_id = (select auth.uid()));

drop policy if exists "authors can manage their posts" on public.posts;
create policy "authors can manage their posts" on public.posts for all to authenticated using (author_id = (select auth.uid())) with check (author_id = (select auth.uid()));

drop policy if exists "authenticated can read active posts" on public.posts;
create policy "authenticated can read active posts" on public.posts for select to authenticated using (status = 'active' and expires_at > timezone('utc', now()));

drop policy if exists "authors can manage post media" on public.post_media;
create policy "authors can manage post media" on public.post_media for all to authenticated
  using (exists (select 1 from public.posts p where p.id = post_id and p.author_id = (select auth.uid())))
  with check (exists (select 1 from public.posts p where p.id = post_id and p.author_id = (select auth.uid())));

drop policy if exists "read post media for active posts" on public.post_media;
create policy "read post media for active posts" on public.post_media for select to authenticated
  using (exists (select 1 from public.posts p where p.id = post_id and p.status = 'active'));

drop policy if exists "authors can manage post circles" on public.post_circles;
create policy "authors can manage post circles" on public.post_circles for all to authenticated
  using (exists (select 1 from public.posts p where p.id = post_id and p.author_id = (select auth.uid())))
  with check (exists (select 1 from public.posts p where p.id = post_id and p.author_id = (select auth.uid())));

drop policy if exists "owners can manage memories" on public.memories;
create policy "owners can manage memories" on public.memories for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "owners can manage memory media" on public.memory_media;
create policy "owners can manage memory media" on public.memory_media for all to authenticated
  using (exists (select 1 from public.memories m where m.id = memory_id and m.user_id = (select auth.uid())))
  with check (exists (select 1 from public.memories m where m.id = memory_id and m.user_id = (select auth.uid())));

drop policy if exists "owners can manage albums" on public.albums;
create policy "owners can manage albums" on public.albums for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

drop policy if exists "authenticated can read reactions" on public.reactions;
create policy "authenticated can read reactions" on public.reactions for select to authenticated using (true);

drop policy if exists "users can manage their reactions" on public.reactions;
create policy "users can manage their reactions" on public.reactions for all to authenticated using (author_id = (select auth.uid())) with check (author_id = (select auth.uid()));

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('echo-posts', 'echo-posts', true, 52428800, array['image/jpeg', 'image/png', 'image/webp', 'video/mp4'])
on conflict (id) do nothing;

drop policy if exists "echo posts upload" on storage.objects;
create policy "echo posts upload" on storage.objects for insert to authenticated
  with check (bucket_id = 'echo-posts' and (storage.foldername(name))[1] = (select auth.uid())::text);

drop policy if exists "echo posts read" on storage.objects;
create policy "echo posts read" on storage.objects for select to authenticated using (bucket_id = 'echo-posts');

drop policy if exists "echo posts public read" on storage.objects;
create policy "echo posts public read" on storage.objects for select to anon using (bucket_id = 'echo-posts');

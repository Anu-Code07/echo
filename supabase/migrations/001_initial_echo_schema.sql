create extension if not exists pgcrypto;
create extension if not exists vector;
create extension if not exists postgis;

create type public.post_type as enum ('photo', 'video', 'text', 'voice', 'album', 'location');
create type public.post_status as enum ('uploading', 'active', 'archived');
create type public.ai_job_type as enum (
  'embed',
  'cluster',
  'journal',
  'search',
  'story',
  'wrapped',
  'movie',
  'reminder'
);
create type public.ai_job_status as enum ('queued', 'processing', 'completed', 'failed');
create type public.notification_type as enum (
  'friend_joined',
  'tagged',
  'commented',
  'shared_memory',
  'memory_reminder',
  'capsule_opened',
  'ai_story_ready',
  'ai_movie_ready'
);

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique,
  display_name text not null default '',
  avatar_url text,
  bio text not null default '',
  memory_count integer not null default 0,
  countries_visited integer not null default 0,
  cities_visited integer not null default 0,
  settings jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table public.circles (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,
  slug text not null,
  color_hex text,
  created_at timestamptz not null default timezone('utc', now()),
  unique (owner_id, slug)
);

create table public.circle_members (
  circle_id uuid not null references public.circles(id) on delete cascade,
  profile_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default timezone('utc', now()),
  primary key (circle_id, profile_id)
);

create table public.posts (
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

create table public.post_media (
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

create table public.post_circles (
  post_id uuid not null references public.posts(id) on delete cascade,
  circle_id uuid not null references public.circles(id) on delete cascade,
  primary key (post_id, circle_id)
);

create table public.memories (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  source_post_id uuid references public.posts(id) on delete set null,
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

create table public.memory_media (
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

create table public.albums (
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

alter table public.memories
  add column album_id uuid references public.albums(id) on delete set null;

create table public.memory_embeddings (
  memory_id uuid primary key references public.memories(id) on delete cascade,
  embedding vector(1536),
  model text not null default 'text-embedding-3-small',
  labels jsonb not null default '[]'::jsonb,
  faces jsonb not null default '[]'::jsonb,
  created_at timestamptz not null default timezone('utc', now())
);

create table public.comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default timezone('utc', now())
);

create table public.reactions (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.posts(id) on delete cascade,
  author_id uuid not null references public.profiles(id) on delete cascade,
  emoji text not null,
  created_at timestamptz not null default timezone('utc', now()),
  unique (post_id, author_id, emoji)
);

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type public.notification_type not null,
  payload jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default timezone('utc', now())
);

create table public.relationships (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null references public.profiles(id) on delete cascade,
  other_profile_id uuid not null references public.profiles(id) on delete cascade,
  first_met_at timestamptz,
  shared_memory_count integer not null default 0,
  trips_together integer not null default 0,
  dinners integer not null default 0,
  cities jsonb not null default '[]'::jsonb,
  stats jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default timezone('utc', now()),
  unique (owner_id, other_profile_id)
);

create table public.ai_jobs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  job_type public.ai_job_type not null,
  status public.ai_job_status not null default 'queued',
  input jsonb not null default '{}'::jsonb,
  output jsonb not null default '{}'::jsonb,
  error text,
  created_at timestamptz not null default timezone('utc', now()),
  updated_at timestamptz not null default timezone('utc', now())
);

create table public.feed_items (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  post_id uuid not null references public.posts(id) on delete cascade,
  created_at timestamptz not null default timezone('utc', now()),
  unique (user_id, post_id)
);

create index posts_author_created_idx on public.posts (author_id, created_at desc);
create index posts_expiry_active_idx on public.posts (expires_at) where status = 'active';
create index memories_user_created_idx on public.memories (user_id, created_at desc);
create index feed_items_user_created_idx on public.feed_items (user_id, created_at desc);
create index notifications_user_created_idx on public.notifications (user_id, created_at desc);
create index ai_jobs_user_created_idx on public.ai_jobs (user_id, created_at desc);
create index memory_embeddings_embedding_idx
  on public.memory_embeddings
  using ivfflat (embedding vector_cosine_ops)
  with (lists = 100);

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username, display_name)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1)),
    coalesce(new.raw_user_meta_data->>'display_name', split_part(new.email, '@', 1))
  )
  on conflict (id) do nothing;

  insert into public.circles (owner_id, name, slug, color_hex)
  values
    (new.id, 'Family', 'family', '#FFE566'),
    (new.id, 'Close Friends', 'close-friends', '#FFB8D0'),
    (new.id, 'Friends', 'friends', '#7EC8FF'),
    (new.id, 'Work', 'work', '#C8F0A0'),
    (new.id, 'Public', 'public', '#B8F06A');

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

alter table public.profiles enable row level security;
alter table public.circles enable row level security;
alter table public.circle_members enable row level security;
alter table public.posts enable row level security;
alter table public.post_media enable row level security;
alter table public.post_circles enable row level security;
alter table public.memories enable row level security;
alter table public.memory_media enable row level security;
alter table public.albums enable row level security;
alter table public.memory_embeddings enable row level security;
alter table public.comments enable row level security;
alter table public.reactions enable row level security;
alter table public.notifications enable row level security;
alter table public.relationships enable row level security;
alter table public.ai_jobs enable row level security;
alter table public.feed_items enable row level security;

create policy "profiles are publicly readable"
  on public.profiles
  for select
  to authenticated
  using (true);

create policy "users can update their own profile"
  on public.profiles
  for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

create policy "owners can read their circles"
  on public.circles
  for select
  to authenticated
  using ((select auth.uid()) = owner_id);

create policy "owners can manage their circles"
  on public.circles
  for all
  to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy "owners can manage their circle members"
  on public.circle_members
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.circles circles
      where circles.id = circle_id
        and circles.owner_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.circles circles
      where circles.id = circle_id
        and circles.owner_id = (select auth.uid())
    )
  );

create policy "authors can manage their posts"
  on public.posts
  for all
  to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);

create policy "users can read visible feed items"
  on public.feed_items
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "authors can manage post media"
  on public.post_media
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.posts posts
      where posts.id = post_id
        and posts.author_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.posts posts
      where posts.id = post_id
        and posts.author_id = (select auth.uid())
    )
  );

create policy "authors can manage post circles"
  on public.post_circles
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.posts posts
      where posts.id = post_id
        and posts.author_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.posts posts
      where posts.id = post_id
        and posts.author_id = (select auth.uid())
    )
  );

create policy "owners can manage memories"
  on public.memories
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "owners can manage memory media"
  on public.memory_media
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.memories memories
      where memories.id = memory_id
        and memories.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.memories memories
      where memories.id = memory_id
        and memories.user_id = (select auth.uid())
    )
  );

create policy "owners can manage albums"
  on public.albums
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "owners can manage embeddings"
  on public.memory_embeddings
  for all
  to authenticated
  using (
    exists (
      select 1
      from public.memories memories
      where memories.id = memory_id
        and memories.user_id = (select auth.uid())
    )
  )
  with check (
    exists (
      select 1
      from public.memories memories
      where memories.id = memory_id
        and memories.user_id = (select auth.uid())
    )
  );

create policy "visible post comments are readable"
  on public.comments
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.feed_items feed_items
      where feed_items.post_id = comments.post_id
        and feed_items.user_id = (select auth.uid())
    )
    or exists (
      select 1
      from public.posts posts
      where posts.id = comments.post_id
        and posts.author_id = (select auth.uid())
    )
  );

create policy "authenticated users can create comments on visible posts"
  on public.comments
  for insert
  to authenticated
  with check (
    (select auth.uid()) = author_id
    and (
      exists (
        select 1
        from public.feed_items feed_items
        where feed_items.post_id = comments.post_id
          and feed_items.user_id = (select auth.uid())
      )
      or exists (
        select 1
        from public.posts posts
        where posts.id = comments.post_id
          and posts.author_id = (select auth.uid())
      )
    )
  );

create policy "visible post reactions are readable"
  on public.reactions
  for select
  to authenticated
  using (
    exists (
      select 1
      from public.feed_items feed_items
      where feed_items.post_id = reactions.post_id
        and feed_items.user_id = (select auth.uid())
    )
    or exists (
      select 1
      from public.posts posts
      where posts.id = reactions.post_id
        and posts.author_id = (select auth.uid())
    )
  );

create policy "authenticated users can manage their reactions"
  on public.reactions
  for all
  to authenticated
  using ((select auth.uid()) = author_id)
  with check ((select auth.uid()) = author_id);

create policy "users can read their notifications"
  on public.notifications
  for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "users can update their notifications"
  on public.notifications
  for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "users can manage their relationships"
  on public.relationships
  for all
  to authenticated
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

create policy "users can manage their ai jobs"
  on public.ai_jobs
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

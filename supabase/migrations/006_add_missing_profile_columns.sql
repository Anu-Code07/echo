-- Add missing columns to profiles table
-- These columns are referenced in the code but missing from the schema

alter table public.profiles
  add column if not exists email text,
  add column if not exists full_name text;

-- Populate email from auth.users for existing profiles
update public.profiles p
set email = u.email
from auth.users u
where p.id = u.id and p.email is null;

-- Populate full_name from display_name or email for existing profiles
update public.profiles
set full_name = coalesce(
  nullif(full_name, ''),
  nullif(display_name, ''),
  split_part(coalesce(email, ''), '@', 1),
  'User'
)
where full_name is null or full_name = '';

-- Update the handle_new_user function to properly handle these columns
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_name text;
  v_username text;
  v_full_name text;
begin
  v_full_name := coalesce(
    new.raw_user_meta_data->>'full_name',
    new.raw_user_meta_data->>'name',
    ''
  );
  
  v_name := coalesce(
    nullif(v_full_name, ''),
    new.raw_user_meta_data->>'display_name',
    split_part(coalesce(new.email, ''), '@', 1),
    'User'
  );
  
  v_username := coalesce(
    new.raw_user_meta_data->>'username',
    split_part(coalesce(new.email, ''), '@', 1)
  );

  insert into public.profiles (id, email, full_name, avatar_url, username, display_name)
  values (
    new.id,
    new.email,
    v_full_name,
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

-- Recreate the trigger to use the updated function
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute procedure public.handle_new_user();

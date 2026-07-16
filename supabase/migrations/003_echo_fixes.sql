-- Echo fixes: expose RPCs to PostgREST, notification helper, storage mime types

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

revoke all on function public.archive_expired_posts() from public;
grant execute on function public.archive_expired_posts() to authenticated, service_role;

create or replace function public.notify_post_author(
  p_post_id uuid,
  p_type public.notification_type,
  p_payload jsonb default '{}'::jsonb
)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_author_id uuid;
begin
  select author_id into v_author_id from public.posts where id = p_post_id;
  if v_author_id is null or v_author_id = (select auth.uid()) then
    return;
  end if;

  insert into public.notifications (user_id, type, payload)
  values (v_author_id, p_type, p_payload);
end;
$$;

revoke all on function public.notify_post_author(uuid, public.notification_type, jsonb) from public;
grant execute on function public.notify_post_author(uuid, public.notification_type, jsonb) to authenticated;

drop policy if exists "users insert own notifications" on public.notifications;
create policy "users insert own notifications"
  on public.notifications
  for insert
  to authenticated
  with check (user_id = (select auth.uid()));

update storage.buckets
set allowed_mime_types = array[
  'image/jpeg',
  'image/png',
  'image/webp',
  'video/mp4',
  'audio/mp4',
  'audio/m4a',
  'audio/aac',
  'audio/mpeg'
]
where id = 'echo-posts';

notify pgrst, 'reload schema';

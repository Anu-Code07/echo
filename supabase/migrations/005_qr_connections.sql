-- Bidirectional friend connections via QR scan

create or replace function public.connect_with_user(p_other_profile_id uuid)
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_me uuid := auth.uid();
begin
  if v_me is null then
    raise exception 'Not authenticated';
  end if;
  if v_me = p_other_profile_id then
    raise exception 'Cannot connect with yourself';
  end if;
  if not exists (select 1 from public.profiles where id = p_other_profile_id) then
    raise exception 'User not found';
  end if;

  insert into public.relationships (owner_id, other_profile_id, first_met_at)
  values (v_me, p_other_profile_id, timezone('utc', now()))
  on conflict (owner_id, other_profile_id) do nothing;

  insert into public.relationships (owner_id, other_profile_id, first_met_at)
  values (p_other_profile_id, v_me, timezone('utc', now()))
  on conflict (owner_id, other_profile_id) do nothing;
end;
$$;

revoke all on function public.connect_with_user(uuid) from public;
grant execute on function public.connect_with_user(uuid) to authenticated;

notify pgrst, 'reload schema';

-- Fixes error 23503 on journal_entries insert: public.users rows were only
-- created by a client-side insert after signUp(), which RLS blocks when email
-- confirmation is enabled (no session yet). A security-definer trigger on
-- auth.users now owns row creation, with a backfill for existing users.
-- Also tracks the complete_onboarding RPC (previously dashboard-only).
-- Run in the Supabase SQL editor.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Backfill rows for auth users created before the trigger existed.
insert into public.users (id)
select id from auth.users
on conflict (id) do nothing;

-- Upserts (not updates) so onboarding self-heals if the users row is missing.
create or replace function public.complete_onboarding(
  p_user_id uuid,
  p_name text,
  p_focus_areas text,
  p_biggest_challenge text,
  p_reminder_time text
)
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if p_user_id is distinct from auth.uid() then
    raise exception 'complete_onboarding: p_user_id does not match auth.uid()';
  end if;

  insert into public.users (id, name, focus_areas, biggest_challenge, reminder_time, has_completed_onboarding)
  values (p_user_id, p_name, p_focus_areas, p_biggest_challenge, p_reminder_time, true)
  on conflict (id) do update set
    name = excluded.name,
    focus_areas = excluded.focus_areas,
    biggest_challenge = excluded.biggest_challenge,
    reminder_time = excluded.reminder_time,
    has_completed_onboarding = true;
end;
$$;

notify pgrst, 'reload schema';

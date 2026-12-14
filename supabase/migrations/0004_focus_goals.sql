-- Weekly goals per focus area ("fitness: 3 days a week").
-- Streaks and progress are computed in the app from journal_entries, so
-- users.streak_count is no longer read or written.
-- Run in the Supabase SQL editor.

create table if not exists public.focus_goals (
  user_id uuid not null references public.users (id) on delete cascade,
  focus_area text not null,
  weekly_target integer not null check (weekly_target between 1 and 7),
  updated_at timestamptz not null default now(),
  primary key (user_id, focus_area)
);

alter table public.focus_goals enable row level security;

drop policy if exists "Users can view own focus goals" on public.focus_goals;
create policy "Users can view own focus goals" on public.focus_goals
  for select using (auth.uid() = user_id);

drop policy if exists "Users can insert own focus goals" on public.focus_goals;
create policy "Users can insert own focus goals" on public.focus_goals
  for insert with check (auth.uid() = user_id);

drop policy if exists "Users can update own focus goals" on public.focus_goals;
create policy "Users can update own focus goals" on public.focus_goals
  for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

drop policy if exists "Users can delete own focus goals" on public.focus_goals;
create policy "Users can delete own focus goals" on public.focus_goals
  for delete using (auth.uid() = user_id);

notify pgrst, 'reload schema';

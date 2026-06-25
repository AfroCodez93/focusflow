-- Baseline schema for FocusFlow, reverse-engineered from the app's current
-- Supabase usage (lib/features/profile, lib/features/journal, lib/features/auth).
-- Run in the Supabase SQL editor, then reload the schema cache:
--   notify pgrst, 'reload schema';

create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  name text,
  role text,
  reminder_time text,
  streak_count integer not null default 0,
  has_completed_onboarding boolean not null default false,
  notifications_enabled boolean not null default false,
  last_notif_date timestamptz,
  is_pro boolean not null default false,
  focus_areas text,
  biggest_challenge text
);

alter table public.users enable row level security;

create policy "Users can view own row" on public.users
  for select using (auth.uid() = id);

create policy "Users can insert own row" on public.users
  for insert with check (auth.uid() = id);

create policy "Users can update own row" on public.users
  for update using (auth.uid() = id);

create table if not exists public.journal_entries (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  created_at timestamptz not null default now(),
  highlight text
);

alter table public.journal_entries enable row level security;

create policy "Users can view own journal entries" on public.journal_entries
  for select using (auth.uid() = user_id);

create policy "Users can insert own journal entries" on public.journal_entries
  for insert with check (auth.uid() = user_id);

create policy "Users can update own journal entries" on public.journal_entries
  for update using (auth.uid() = user_id);

create policy "Users can delete own journal entries" on public.journal_entries
  for delete using (auth.uid() = user_id);

notify pgrst, 'reload schema';

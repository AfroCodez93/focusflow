alter table public.journal_entries add column if not exists body text;
alter table public.journal_entries add column if not exists focus_area text;

notify pgrst, 'reload schema';

-- ============================================================================
-- Habit Tracker — Supabase Database Setup
-- Run this entire script in your Supabase Dashboard -> SQL Editor -> New query.
-- ============================================================================

-- 1. Create the "habits" table
-- Stores each user's habit names. Streaks are NOT stored here; they are
-- calculated in JavaScript from the check-in dates below.
create table if not exists public.habits (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 100),
  created_at timestamptz not null default now()
);

-- 2. Create the "habit_checkins" table
-- Stores one row per habit per checked-in local calendar day (YYYY-MM-DD).
-- "on delete cascade" ensures check-ins are automatically deleted when a habit is deleted.
-- "unique (habit_id, day)" prevents duplicate check-ins for the same habit on the same day.
create table if not exists public.habit_checkins (
  id uuid primary key default gen_random_uuid(),
  habit_id uuid not null references public.habits(id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
  day date not null,
  created_at timestamptz not null default now(),
  unique (habit_id, day)
);

-- Optional indexes to keep queries fast as check-ins grow
create index if not exists habits_user_id_idx on public.habits (user_id);
create index if not exists habit_checkins_user_day_idx on public.habit_checkins (user_id, day desc);

-- 3. Enable Row Level Security (RLS) on both tables
-- Without RLS, anyone with the public anon key could read or modify all rows.
-- With RLS enabled, Postgres blocks all access unless a policy explicitly allows it.
alter table public.habits enable row level security;
alter table public.habit_checkins enable row level security;

-- 4. RLS Policies for "habits"
-- Each user can only SELECT, INSERT, UPDATE, and DELETE their own rows (user_id = auth.uid()).
create policy "Users can view their own habits"
  on public.habits
  for select
  using (user_id = auth.uid());

create policy "Users can create their own habits"
  on public.habits
  for insert
  with check (user_id = auth.uid());

create policy "Users can update their own habits"
  on public.habits
  for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "Users can delete their own habits"
  on public.habits
  for delete
  using (user_id = auth.uid());

-- 5. RLS Policies for "habit_checkins"
-- Each user can only SELECT, INSERT, UPDATE, and DELETE their own check-ins (user_id = auth.uid()).
create policy "Users can view their own checkins"
  on public.habit_checkins
  for select
  using (user_id = auth.uid());

create policy "Users can create their own checkins"
  on public.habit_checkins
  for insert
  with check (user_id = auth.uid());

create policy "Users can update their own checkins"
  on public.habit_checkins
  for update
  using (user_id = auth.uid())
  with check (user_id = auth.uid());

create policy "Users can delete their own checkins"
  on public.habit_checkins
  for delete
  using (user_id = auth.uid());

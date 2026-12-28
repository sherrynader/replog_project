-- MoveMate database: nine tables, their security rules and photo storage.
-- Run this once in the Supabase SQL Editor, then run seed_exercises.sql.
-- begin and commit make it all or nothing: if one line fails, nothing is kept.

begin;

-- Tables ---------------------------------------------------------------------

-- One row for each user. The id is the same as the user's login id.
create table public.profiles (
  id uuid primary key default auth.uid()
    references auth.users (id) on delete cascade,
  full_name text not null,
  birth_date date,
  height_cm numeric(4, 1) check (height_cm between 100 and 250),
  fitness_goal text
    check (fitness_goal in ('lose_weight', 'build_muscle', 'stay_fit')),
  level text check (level in ('beginner', 'intermediate', 'advanced')),
  avatar_url text
);

create table public.exercises (
  id uuid primary key default gen_random_uuid(),
  -- Empty for a starter exercise, otherwise the user who added it.
  user_id uuid default auth.uid() references auth.users (id) on delete cascade,
  name text not null,
  muscle_group text not null check (
    muscle_group in ('chest', 'back', 'legs', 'shoulders', 'arms', 'core')
  ),
  equipment text,
  instructions text,
  -- Link to a demonstration video. Empty when the exercise has none.
  video_url text,
  -- Folder with two photos: 0.jpg is the start and 1.jpg the finish.
  image_url text
);

create table public.favorite_exercises (
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  exercise_id uuid not null
    references public.exercises (id) on delete cascade,
  -- The two together are the key, so a favourite is saved only once.
  primary key (user_id, exercise_id)
);

create table public.workouts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  title text not null,
  workout_date date not null,
  duration_min integer not null check (duration_min >= 0),
  notes text
);

create table public.workout_exercises (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  -- Deleting a workout also deletes its exercises.
  workout_id uuid not null references public.workouts (id) on delete cascade,
  -- Deleting an exercise only empties this. The name and muscle group stay.
  exercise_id uuid references public.exercises (id) on delete set null,
  exercise_name text not null,
  muscle_group text not null check (
    muscle_group in ('chest', 'back', 'legs', 'shoulders', 'arms', 'core')
  ),
  sets integer not null check (sets > 0),
  reps integer not null check (reps > 0),
  weight_kg numeric(6, 2) not null default 0 check (weight_kg >= 0)
);

-- The app refuses future dates. The database does not check them, because its
-- clock is in UTC: after midnight in Cairo, today would count as the future.
create table public.activities (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  type text not null
    check (type in ('walk', 'run', 'cycle', 'swim', 'other')),
  duration_min integer not null check (duration_min > 0),
  distance_km numeric(5, 2) check (distance_km > 0),
  activity_date date not null
);

create table public.water_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  amount_ml integer not null check (amount_ml > 0),
  log_date date not null,
  -- Many rows share a day, so undo needs this to find the latest one.
  created_at timestamptz not null default now()
);

create table public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  type text not null check (
    type in (
      'weekly_workouts',
      'weekly_active_minutes',
      'daily_water_ml',
      'target_weight_kg'
    )
  ),
  target numeric(7, 2) not null check (target > 0),
  unique (user_id, type) -- one goal for each type
);

create table public.weight_logs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid()
    references auth.users (id) on delete cascade,
  weight_kg numeric(4, 1) not null check (weight_kg between 30 and 300),
  log_date date not null
);

-- Row Level Security ---------------------------------------------------------
-- Once this is on, a row can be used only when a policy below allows it.
-- "using" checks the rows that exist, "with check" the rows being saved.
-- auth.uid() is the id of the user who sent the request.

alter table public.profiles enable row level security;
alter table public.exercises enable row level security;
alter table public.favorite_exercises enable row level security;
alter table public.workouts enable row level security;
alter table public.workout_exercises enable row level security;
alter table public.activities enable row level security;
alter table public.water_logs enable row level security;
alter table public.goals enable row level security;
alter table public.weight_logs enable row level security;

create policy "Own profile" on public.profiles
  for all to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Policies add up: everyone reads starter exercises, and only the owner can
-- add, change or delete an exercise.
create policy "Read starter exercises" on public.exercises
  for select to authenticated
  using (user_id is null);

create policy "Own exercises" on public.exercises
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Own favourites" on public.favorite_exercises
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Own workouts" on public.workouts
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- The workout must be the user's own too. The inner select obeys the rule
-- above, so it cannot find another user's workout.
create policy "Own workout exercises" on public.workout_exercises
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (
    user_id = (select auth.uid())
    and workout_id in (select id from public.workouts)
  );

create policy "Own activities" on public.activities
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Own water" on public.water_logs
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Own goals" on public.goals
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Own weights" on public.weight_logs
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- Lets signed-in users reach the tables. The policies still choose the rows.
grant select, insert, update, delete on
  public.profiles,
  public.exercises,
  public.favorite_exercises,
  public.workouts,
  public.workout_exercises,
  public.activities,
  public.water_logs,
  public.goals,
  public.weight_logs
to authenticated;

-- Profile photos -------------------------------------------------------------
-- Saved as <user id>/avatar.jpg. The bucket is public, so a photo opens from
-- its link, but each user can write only in the folder named after their id.

insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true);

create policy "Own avatar folder" on storage.objects
  for all to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

commit;

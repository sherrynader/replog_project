-- The Admin Portal: who is an admin, shared exercise management, statistics
-- and a place for exercise photos.
-- Run this once in the Supabase SQL Editor, after schema.sql,
-- seed_exercises.sql and add_exercise_demos.sql.
-- It deletes nothing and leaves the existing tables, rows and rules as they are.
-- begin and commit make it all or nothing: if one line fails, nothing is kept.
--
-- FIRST run this check on its own. It must return no rows, because step 2
-- allows each shared exercise name only once:
--
--   select lower(trim(name)), count(*) from public.exercises
--   where user_id is null group by 1 having count(*) > 1;

begin;

-- 1. Who is an admin ----------------------------------------------------------
-- A separate table, because users can change every column of their own profile.
-- Nobody can add, change or remove a row from the app, only from this editor.

create table public.admins (
  -- The same id as in Authentication > Users. It is the primary key, so one
  -- account cannot be added twice. Passwords stay in Supabase Auth, never here.
  id uuid primary key references auth.users (id) on delete cascade,
  full_name text not null,
  email text not null unique,
  role text not null default 'admin' check (role = 'admin'),
  -- Set this to false to take the admin rights away without deleting the row.
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

alter table public.admins enable row level security;

-- Supabase gives new tables every right, so take them away first.
revoke all on public.admins from anon, authenticated;
grant select on public.admins to authenticated;

-- Admins see only their own row, and everyone else sees nothing.
create policy "Read own admin row" on public.admins
  for select to authenticated
  using (id = (select auth.uid()));

-- The rules and functions below use this to check the person who is asking.
create function public.is_admin() returns boolean
language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.admins
    where id = (select auth.uid()) and role = 'admin' and is_active
  );
$$;

revoke execute on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- 2. Shared exercises ---------------------------------------------------------
-- The new columns are optional, so the exercises that exist stay valid.

alter table public.exercises
  add column description text,
  add column difficulty text
    check (difficulty in ('beginner', 'intermediate', 'advanced')),
  -- Archived exercises leave the library, but old workouts can still use them.
  add column is_archived boolean not null default false;

-- Two shared exercises cannot have the same name. Users' own are not counted.
create unique index shared_exercise_name on public.exercises
  (lower(trim(name))) where user_id is null;

-- Admins manage only the exercises without an owner, never a user's own.
-- There is no delete rule on purpose: admins archive instead.
create policy "Admins add shared exercises" on public.exercises
  for insert to authenticated
  with check (user_id is null and (select public.is_admin()));

create policy "Admins edit shared exercises" on public.exercises
  for update to authenticated
  using (user_id is null and (select public.is_admin()))
  with check (user_id is null and (select public.is_admin()));

-- 3. Read-only information for admins -----------------------------------------
-- These functions can read every row, so each one first checks for an admin.
-- They return only what the screens show: no notes, weights or passwords.
-- The app sends today's date, because the database clock is in UTC.

create function public.check_admin() returns void
language plpgsql stable security definer set search_path = ''
as $$
begin
  if not public.is_admin() then
    raise exception 'Only an admin can do this' using errcode = '42501';
  end if;
end;
$$;

-- One row for each user. Admin accounts are left out.
create function public.admin_users()
returns table (
  id uuid,
  full_name text,
  email text,
  avatar_url text,
  registered_at timestamptz,
  workout_count bigint,
  total_minutes bigint,
  last_workout date
)
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform public.check_admin();

  return query
  select
    u.id,
    coalesce(p.full_name, ''),
    u.email::text,
    p.avatar_url,
    u.created_at,
    count(w.id),
    coalesce(sum(w.duration_min), 0)::bigint,
    max(w.workout_date)
  from auth.users as u
  left join public.profiles as p on p.id = u.id
  left join public.workouts as w on w.user_id = u.id
  where not exists (select 1 from public.admins as a where a.id = u.id)
  group by u.id, p.id;
end;
$$;

-- How many saved workouts use an exercise. Shown before archiving it.
create function public.admin_exercise_usage(p_exercise_id uuid)
returns bigint
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform public.check_admin();

  return (
    select count(distinct e.workout_id)
    from public.workout_exercises as e
    where e.exercise_id = p_exercise_id
  );
end;
$$;

-- All the numbers of the dashboard in one answer.
-- p_week_start is the Saturday that starts this week.
create function public.admin_dashboard(p_today date, p_week_start date)
returns jsonb
language plpgsql stable security definer set search_path = ''
as $$
declare
  result jsonb;
begin
  perform public.check_admin();

  with people as (
    select u.id, (u.created_at at time zone 'Africa/Cairo')::date as joined
    from auth.users as u
    where not exists (select 1 from public.admins as a where a.id = u.id)
  ),
  sessions as (
    select w.id, w.user_id, w.workout_date, w.duration_min
    from public.workouts as w
    join people on people.id = w.user_id
  )
  select jsonb_build_object(
    'total_users', (select count(*) from people),
    -- At least one workout in the last seven days, today included
    'active_users', (
      select count(distinct user_id) from sessions
      where workout_date between p_today - 6 and p_today
    ),
    'total_workouts', (select count(*) from sessions),
    'total_exercises', (
      select count(*) from public.exercises
      where user_id is null and not is_archived
    ),
    'new_users_this_week', (
      select count(*) from people where joined >= p_week_start
    ),
    'workouts_this_week', (
      select count(*) from sessions
      where workout_date between p_week_start and p_week_start + 6
    ),
    'total_minutes', (select coalesce(sum(duration_min), 0) from sessions),
    'average_minutes', (
      select coalesce(round(avg(duration_min)), 0) from sessions
    ),
    -- New users for each day of the last 90 days that had any
    'registrations', (
      select coalesce(
        jsonb_agg(jsonb_build_object('day', joined, 'count', users)
          order by joined), '[]')
      from (
        select joined, count(*) as users from people
        where joined > p_today - 90 group by joined
      ) as days
    ),
    'workouts_by_day', (
      select coalesce(
        jsonb_agg(jsonb_build_object('day', workout_date, 'count', workouts)
          order by workout_date), '[]')
      from (
        select workout_date, count(*) as workouts from sessions
        where workout_date between p_week_start and p_week_start + 6
        group by workout_date
      ) as days
    ),
    -- The five exercises that were logged most often
    'top_exercises', (
      select coalesce(
        jsonb_agg(jsonb_build_object('name', name, 'count', times)
          order by times desc, name), '[]')
      from (
        select e.exercise_name as name, count(*) as times
        from public.workout_exercises as e
        join sessions on sessions.id = e.workout_id
        group by e.exercise_name
        order by times desc, name
        limit 5
      ) as top
    ),
    'muscle_groups', (
      select coalesce(
        jsonb_agg(jsonb_build_object('name', muscle_group, 'count', total)
          order by total desc, muscle_group), '[]')
      from (
        select muscle_group, count(*) as total from public.exercises
        where user_id is null and not is_archived
        group by muscle_group
      ) as muscles
    )
  ) into result;

  return result;
end;
$$;

revoke execute on function
  public.check_admin(),
  public.admin_users(),
  public.admin_exercise_usage(uuid),
  public.admin_dashboard(date, date)
from public, anon, authenticated;

-- check_admin is only for the functions above, so the app does not get it.
grant execute on function
  public.admin_users(),
  public.admin_exercise_usage(uuid),
  public.admin_dashboard(date, date)
to authenticated;

-- 4. Exercise photos ----------------------------------------------------------
-- Anyone can open a photo from its link, but only admins can add one.
-- Supabase refuses files over 5 MB and files that are not pictures.

insert into storage.buckets
  (id, name, public, file_size_limit, allowed_mime_types)
values (
  'exercise-media', 'exercise-media', true, 5242880,
  array['image/jpeg', 'image/png', 'image/webp', 'image/gif']
);

create policy "Admins add exercise photos" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'exercise-media' and (select public.is_admin()));

commit;

-- Afterwards, run make_first_admin.sql to give one account the admin role.

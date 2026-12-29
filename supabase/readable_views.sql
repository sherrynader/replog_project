-- Shows the name and email of the user beside every record.
-- Run this once in the Supabase SQL Editor, after schema.sql.
-- It changes no table and no row. A view is a saved question: each time it is
-- opened, it reads the newest rows and looks up their user by the user_id.
--
-- To see them: Table Editor, then choose the schema "readable" instead of
-- "public". They are only for reading. Changes are made in the real tables.

begin;

-- Emails are private, so the views live in their own schema. The app's users
-- get no rights here, so only the project's own team can open them.
create schema if not exists readable;
revoke all on schema readable from public, anon, authenticated;

create or replace view readable.users as
select p.full_name as user_name, u.email, p.fitness_goal, p.level,
  p.height_cm, p.birth_date, p.id as user_id
from public.profiles p
join auth.users u on u.id = p.id;

create or replace view readable.workouts as
select p.full_name as user_name, u.email, w.title, w.workout_date,
  w.duration_min, w.notes, w.id, w.user_id
from public.workouts w
join auth.users u on u.id = w.user_id
left join public.profiles p on p.id = w.user_id;

create or replace view readable.workout_exercises as
select p.full_name as user_name, u.email, w.title as workout, w.workout_date,
  e.exercise_name, e.muscle_group, e.sets, e.reps, e.weight_kg, e.id, e.user_id
from public.workout_exercises e
join public.workouts w on w.id = e.workout_id
join auth.users u on u.id = e.user_id
left join public.profiles p on p.id = e.user_id;

create or replace view readable.activities as
select p.full_name as user_name, u.email, a.type, a.duration_min,
  a.distance_km, a.activity_date, a.id, a.user_id
from public.activities a
join auth.users u on u.id = a.user_id
left join public.profiles p on p.id = a.user_id;

create or replace view readable.water_logs as
select p.full_name as user_name, u.email, l.amount_ml, l.log_date,
  l.created_at, l.id, l.user_id
from public.water_logs l
join auth.users u on u.id = l.user_id
left join public.profiles p on p.id = l.user_id;

create or replace view readable.goals as
select p.full_name as user_name, u.email, g.type, g.target, g.id, g.user_id
from public.goals g
join auth.users u on u.id = g.user_id
left join public.profiles p on p.id = g.user_id;

create or replace view readable.weight_logs as
select p.full_name as user_name, u.email, l.weight_kg, l.log_date, l.id,
  l.user_id
from public.weight_logs l
join auth.users u on u.id = l.user_id
left join public.profiles p on p.id = l.user_id;

create or replace view readable.favorite_exercises as
select p.full_name as user_name, u.email, e.name as exercise, e.muscle_group,
  f.exercise_id, f.user_id
from public.favorite_exercises f
join public.exercises e on e.id = f.exercise_id
join auth.users u on u.id = f.user_id
left join public.profiles p on p.id = f.user_id;

-- Only the exercises that users added. The starter ones have no user.
create or replace view readable.user_exercises as
select p.full_name as user_name, u.email, e.name as exercise, e.muscle_group,
  e.equipment, e.id, e.user_id
from public.exercises e
join auth.users u on u.id = e.user_id
left join public.profiles p on p.id = e.user_id;

commit;

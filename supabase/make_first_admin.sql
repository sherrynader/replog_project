-- Gives one existing account the admin role.
-- Run this in the Supabase SQL Editor after add_admin_portal.sql.
--
-- FIRST create the account: Authentication > Users > Add user > Create new
-- user. Choose the password there, never in this file, and tick Auto Confirm.
-- If the email already exists and you did not create it, stop: someone else
-- registered it, and this file would make that person an admin.
--
-- It is safe to run more than once. Change the email and name here if needed.

begin;

-- The id comes from Supabase Auth, so both records always match.
insert into public.admins (id, full_name, email)
select id, 'MoveMate Admin', email
from auth.users
where email = 'admin@movemate.com'
on conflict (id) do nothing;

-- The app shows the name from the profile, like for every other user.
insert into public.profiles (id, full_name)
select id, full_name from public.admins
where email = 'admin@movemate.com'
on conflict (id) do update set full_name = excluded.full_name
where profiles.full_name = '';

commit;

-- Show the result. It must be one row, and same_id must be true.
-- No row means the account was not created yet.
select
  a.id, a.full_name, a.email, a.role, a.is_active, a.created_at,
  u.id = a.id as same_id,
  u.email_confirmed_at is not null as can_log_in
from public.admins as a
join auth.users as u on u.email = a.email;

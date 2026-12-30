# RepLog

A fitness tracker for Android, made with Flutter and Supabase.

## What it does

- Exercise library with photos, videos, search and favourites
- Workouts: plan one, start it with a live timer, and see your history
- Activities, water and goals
- Progress: weekly chart, body weight and personal records
- Suggested workouts that fit your equipment and let muscles rest
- Admin portal for users and shared exercises

## Run it

1. Run `flutter pub get`.
2. Connect an Android phone or start an emulator.
3. Run `flutter run`.

## Emails for Forgot password

The app sends a code by email. This needs two settings in Supabase:

1. Authentication > SMTP Settings: turn on custom SMTP. Without it, only
   members of the Supabase team get emails.
2. Authentication > Email Templates > Reset password: paste
   `supabase/reset_password_email.html`.

## Folders

- `lib/core`: rules, colours, theme and navigation
- `lib/models`: the data classes
- `lib/notifiers`: the state (Riverpod) and all Supabase requests
- `lib/screens`: the pages, one folder for each part of the app
- `lib/widgets`: the parts that pages share
- `supabase`: the database tables and starter data
- `test`: the automatic tests

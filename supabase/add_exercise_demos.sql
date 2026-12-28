-- Demonstrations for the 30 starter exercises: photos for all of them, and
-- videos where a suitable one exists.
-- Run this in Supabase after schema.sql and seed_exercises.sql.
-- It is safe to run more than once, and it does not change anything else.
--
-- Photos: Free Exercise DB (github.com/yuhonas/free-exercise-db), public domain.
-- Videos: Goulart, wger.de, CC BY-SA 4.0. The app shows this under each video.

alter table public.exercises add column if not exists video_url text;
alter table public.exercises add column if not exists image_url text;

update public.exercises as saved
set
  image_url = 'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/' || demo.photos,
  -- Joining text with null gives null, so these exercises get no video.
  video_url = 'https://wger.de/media/exercise-video/' || demo.video
from (
  values
    ('Bench press', 'Barbell_Bench_Press_-_Medium_Grip',
     '73/47859f3d-7cba-4faf-8ce5-62508fa97e20.MP4'),
    ('Push-up', 'Pushups',
     null),
    ('Incline dumbbell press', 'Incline_Dumbbell_Press',
     '537/e8987644-a057-43e4-a404-b9794dfe23ad.mp4'),
    ('Dumbbell fly', 'Dumbbell_Flyes',
     '238/8b5935a2-0cfb-4579-9e8f-40b6218d1d25.MP4'),
    ('Cable crossover', 'Cable_Crossover',
     '1691/d6f679ac-5ab1-489b-97e5-2425d4606698.MP4'),
    ('Pull-up', 'Pullups',
     '475/11ab2a25-ca6b-481f-9161-1043c17e2534.mp4'),
    ('Lat pulldown', 'Wide-Grip_Lat_Pulldown',
     '355/f4e760e3-bc34-4aa1-a1b4-650a07338377.mp4'),
    ('Bent-over row', 'Bent_Over_Barbell_Row',
     '83/12124ca7-a180-47df-b7a8-98a5f0b6dd3d.mp4'),
    ('Seated cable row', 'Seated_Cable_Rows',
     '1117/164a6d0d-dacf-44f3-81f1-8e74a35b0300.mp4'),
    ('One-arm dumbbell row', 'One-Arm_Dumbbell_Row',
     '81/e77555c7-8165-44c9-904d-2007471d8232.mp4'),
    ('Squat', 'Barbell_Squat',
     '615/4a49b327-60a9-4e14-838f-42146a0f8c47.mp4'),
    ('Romanian deadlift', 'Romanian_Deadlift',
     '507/b683ff23-5eb7-4631-bd82-12ca7cd61165.mp4'),
    ('Leg press', 'Leg_Press',
     '371/ead7ed04-41e9-46f2-86c4-72694229ba72.mp4'),
    ('Walking lunge', 'Bodyweight_Walking_Lunge',
     '206/bbf28534-6771-4bb3-934a-e8a7cb7961b8.mp4'),
    ('Standing calf raise', 'Standing_Dumbbell_Calf_Raise',
     '622/53776e4d-a2f3-4042-b3c1-b0f2be2d99af.mp4'),
    ('Overhead press', 'Standing_Military_Press',
     '687/5f488060-d579-42f3-b9db-a74f533a92e4.mp4'),
    ('Lateral raise', 'Side_Lateral_Raise',
     '348/db747ec0-6f38-4735-a0e4-5e5048a7536c.mp4'),
    ('Front raise', 'Front_Two-Dumbbell_Raise',
     '256/c45375e3-e0a6-4d1b-ac0d-0364c97e399f.mp4'),
    ('Reverse fly', 'Reverse_Flyes',
     '82/47041d26-85e6-427c-93c0-2c8991aa32c1.mp4'),
    ('Face pull', 'Face_Pull',
     '222/8cce1853-e034-4953-8c41-0ba52b4442e7.mp4'),
    ('Biceps curl', 'Dumbbell_Bicep_Curl',
     '92/4b2bd6aa-6104-48c1-a7db-4a333dc2aff0.mp4'),
    ('Hammer curl', 'Hammer_Curls',
     '272/90caa959-13da-4620-94cb-d99212158bb8.mp4'),
    ('Triceps pushdown', 'Triceps_Pushdown',
     '660/be6eded8-0bbb-4590-8240-07fc3f1fee36.MP4'),
    ('Overhead triceps extension', 'Standing_Dumbbell_Triceps_Extension',
     '211/12fa59a1-5578-4b5c-bb23-f71bc98afa09.MP4'),
    ('Bench dip', 'Bench_Dips',
     null),
    ('Plank', 'Plank',
     null),
    ('Crunch', 'Crunches',
     null),
    ('Russian twist', 'Russian_Twist',
     null),
    ('Dead bug', 'Dead_Bug',
     null),
    ('Hanging knee raise', 'Hanging_Leg_Raise',
     null)
) as demo (name, photos, video)
-- Only the starter exercises, never one that a user added.
where saved.user_id is null
  and saved.name = demo.name;

-- Show the result: 30 exercises, 30 with photos and 23 with a video.
select
  count(*) as exercises,
  count(image_url) as with_photos,
  count(video_url) as with_video
from public.exercises
where user_id is null;

-- Starter exercises that every user can see: 30 rows, five for each muscle.
-- Run this in Supabase after schema.sql, because it needs the exercises table.
-- It is safe to run more than once: exercises already there are skipped.

insert into public.exercises
  (user_id, name, muscle_group, equipment, instructions)
select
  null::uuid, -- No owner, so this is a starter exercise.
  starter.name,
  starter.muscle_group,
  starter.equipment,
  starter.instructions
from (
  values
    -- Chest
    ('Bench press', 'chest', 'Barbell',
     'Lie on the bench with your feet flat on the floor. Lower the bar slowly to the middle of your chest, then press it up. Ask someone to spot you when the weight is heavy.'),
    ('Push-up', 'chest', 'Bodyweight',
     'Place your hands slightly wider than your shoulders and keep your body straight. Lower your chest towards the floor, then push back up. Rest on your knees if this is too hard.'),
    ('Incline dumbbell press', 'chest', 'Dumbbells',
     'Set the bench to a low incline and hold the dumbbells at chest height. Press them up until your arms are almost straight. Lower them slowly.'),
    ('Dumbbell fly', 'chest', 'Dumbbells',
     'Lie on the bench with the dumbbells above your chest and your elbows slightly bent. Open your arms until you feel a gentle stretch. Bring the dumbbells back together with control.'),
    ('Cable crossover', 'chest', 'Cable machine',
     'Stand between the cables with one foot forward and a handle in each hand. Bring your hands together in front of your chest. Return slowly without letting the weights pull you back.'),

    -- Back
    ('Pull-up', 'back', 'Pull-up bar',
     'Hang from the bar with your hands slightly wider than your shoulders. Pull until your chin is above the bar, then lower yourself slowly. Use a band for help if you need it.'),
    ('Lat pulldown', 'back', 'Cable machine',
     'Sit with your thighs under the pads and hold the bar wide. Pull the bar down to your upper chest while keeping your back straight. Let it rise slowly.'),
    ('Bent-over row', 'back', 'Barbell',
     'Bend at your hips with your knees soft and your back flat. Pull the bar towards your lower ribs, then lower it slowly. Use a lighter weight if your back starts to round.'),
    ('Seated cable row', 'back', 'Cable machine',
     'Sit tall with your knees slightly bent. Pull the handle towards your stomach and squeeze your shoulder blades together. Return slowly without leaning forward.'),
    ('One-arm dumbbell row', 'back', 'Dumbbell',
     'Rest one hand and one knee on a bench and keep your back flat. Pull the dumbbell towards your hip, then lower it slowly. Do the same number on each side.'),

    -- Legs
    ('Squat', 'legs', 'Barbell',
     'Rest the bar on your upper back and stand with your feet at shoulder width. Bend your knees and hips while keeping your chest up. Push through your whole foot to stand.'),
    ('Romanian deadlift', 'legs', 'Barbell',
     'Hold the bar in front of your thighs with your knees slightly bent. Push your hips back and lower the bar close to your legs with a flat back. Stand up by moving your hips forward.'),
    ('Leg press', 'legs', 'Leg press machine',
     'Place your feet at shoulder width on the platform. Lower it until your knees are bent to about 90 degrees, then press it away. Do not lock your knees at the top.'),
    ('Walking lunge', 'legs', 'Bodyweight',
     'Take a long step forward and lower your back knee towards the floor. Push through your front foot and step into the next lunge. Keep your chest up.'),
    ('Standing calf raise', 'legs', 'Bodyweight',
     'Stand tall and hold a wall for balance. Rise onto your toes and pause for a moment. Lower your heels slowly.'),

    -- Shoulders
    ('Overhead press', 'shoulders', 'Barbell',
     'Hold the bar at shoulder height and tighten your stomach. Press it overhead until your arms are straight, then lower it slowly. Avoid leaning back.'),
    ('Lateral raise', 'shoulders', 'Dumbbells',
     'Stand with the dumbbells at your sides and your elbows slightly bent. Raise your arms out to shoulder height. Lower them slowly without swinging.'),
    ('Front raise', 'shoulders', 'Dumbbells',
     'Hold the dumbbells in front of your thighs. Raise them forward to shoulder height with your arms almost straight. Lower them with control.'),
    ('Reverse fly', 'shoulders', 'Dumbbells',
     'Bend forward at your hips with a flat back and let your arms hang down. Raise the dumbbells out to the sides. Lower them slowly and keep your neck relaxed.'),
    ('Face pull', 'shoulders', 'Cable machine',
     'Set the cable at face height and hold both ends of the rope. Pull it towards your face with your elbows high. Return slowly and use a light weight.'),

    -- Arms
    ('Biceps curl', 'arms', 'Dumbbells',
     'Stand with the dumbbells at your sides and your palms facing forward. Bend your elbows to lift the weights without swinging. Lower them slowly.'),
    ('Hammer curl', 'arms', 'Dumbbells',
     'Hold the dumbbells with your palms facing each other. Lift them towards your shoulders while keeping your elbows close to your body. Lower them slowly.'),
    ('Triceps pushdown', 'arms', 'Cable machine',
     'Hold the bar with your elbows close to your sides. Push down until your arms are straight. Let the bar rise slowly without moving your elbows.'),
    ('Overhead triceps extension', 'arms', 'Dumbbell',
     'Hold one dumbbell above your head with both hands. Bend your elbows to lower it behind your head, then straighten your arms. Start with a light weight.'),
    ('Bench dip', 'arms', 'Bench',
     'Place your hands on the edge of a stable bench and your feet in front of you. Bend your elbows to lower your body a little, then push up. Stop if your shoulders hurt.'),

    -- Core
    ('Plank', 'core', 'Bodyweight',
     'Rest on your forearms and toes with your body in a straight line. Tighten your stomach and keep breathing. Stop when your hips begin to drop.'),
    ('Crunch', 'core', 'Bodyweight',
     'Lie on your back with your knees bent. Lift your shoulders off the floor by tightening your stomach. Lower slowly and do not pull on your neck.'),
    ('Russian twist', 'core', 'Bodyweight',
     'Sit with your knees bent and lean back a little with a straight back. Turn your upper body slowly from side to side. Keep your heels on the floor to make it easier.'),
    ('Dead bug', 'core', 'Bodyweight',
     'Lie on your back with your arms up and your knees bent above your hips. Lower one arm and the opposite leg while your lower back stays on the floor. Return and change sides.'),
    ('Hanging knee raise', 'core', 'Pull-up bar',
     'Hang from the bar with straight arms. Lift your knees towards your chest without swinging. Lower your legs slowly.')
) as starter (name, muscle_group, equipment, instructions)
-- Skip an exercise when a starter exercise with the same name already exists.
where not exists (
  select 1
  from public.exercises as saved
  where saved.user_id is null
    and saved.name = starter.name
);

-- Show the result: each muscle group should have 5, which makes 30 in total.
select muscle_group, count(*) as exercises
from public.exercises
where user_id is null
group by muscle_group
order by muscle_group;

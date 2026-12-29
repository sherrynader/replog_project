import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/validators.dart';
import '../../models/goal.dart';
import '../../models/profile.dart';
import '../../models/weight_log.dart';
import '../../notifiers/equipment_notifier.dart';
import '../../notifiers/goals_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../notifiers/questions_notifier.dart';
import '../../notifiers/weight_notifier.dart';
import '../../widgets/app_button.dart';
import '../../widgets/equipment_picker.dart';
import '../../widgets/option_card.dart';
import '../../widgets/photo_question.dart';
import '../../widgets/photo_source_sheet.dart';
import '../../widgets/submit_button.dart';
import '../home/home_header.dart';

/// One possible answer: what is saved, and what the user sees.
typedef Option = ({String value, IconData icon, String title, String detail});

const List<Option> goalOptions = [
  (
    value: 'lose_weight',
    icon: Icons.local_fire_department_rounded,
    title: 'Lose weight',
    detail: 'Burn more and stay active',
  ),
  (
    value: 'build_muscle',
    icon: Icons.fitness_center_rounded,
    title: 'Build muscle',
    detail: 'Get stronger with weights',
  ),
  (
    value: 'stay_fit',
    icon: Icons.favorite_rounded,
    title: 'Stay fit',
    detail: 'Keep a healthy routine',
  ),
];

const List<Option> levelOptions = [
  (
    value: 'beginner',
    icon: Icons.looks_one_rounded,
    title: 'Beginner',
    detail: 'I am new, or coming back after a long break',
  ),
  (
    value: 'intermediate',
    icon: Icons.looks_two_rounded,
    title: 'Intermediate',
    detail: 'I train often and know the main exercises',
  ),
  (
    value: 'advanced',
    icon: Icons.looks_3_rounded,
    title: 'Advanced',
    detail: 'I have trained regularly for years',
  ),
];

const List<Option> placeOptions = [
  (
    value: 'gym',
    icon: Icons.fitness_center_rounded,
    title: 'Gym',
    detail: 'With machines and weights',
  ),
  (
    value: 'home',
    icon: Icons.home_rounded,
    title: 'Home',
    detail: 'With little or no equipment',
  ),
];

const List<Option> daysOptions = [
  (
    value: '2',
    icon: Icons.calendar_today_rounded,
    title: '2 days',
    detail: 'An easy start',
  ),
  (
    value: '3',
    icon: Icons.calendar_today_rounded,
    title: '3 days',
    detail: 'With a rest day between workouts',
  ),
  (
    value: '4',
    icon: Icons.calendar_today_rounded,
    title: '4 days',
    detail: 'For a steady routine',
  ),
  (
    value: '5',
    icon: Icons.calendar_today_rounded,
    title: '5 days',
    detail: 'For people who train a lot',
  ),
];

/// The questions a new user answers once, one on each step. The answers fill
/// the profile and the weekly goal, which the suggested workout uses.
class QuestionsScreen extends ConsumerStatefulWidget {
  const QuestionsScreen({super.key});

  @override
  ConsumerState<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends ConsumerState<QuestionsScreen> {
  static const _titles = [
    'What is your goal?',
    'What is your level?',
    'Where do you train?',
    'What equipment can you use?',
    'How often do you want to train?',
    'Your height and weight',
    'Add a profile photo',
  ];

  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();

  int _step = 0;

  // The answers, null until the user taps one
  String? _goal;
  String? _level;
  String? _place;
  String? _days;
  Uint8List? _photo;

  bool _isBusy = false; // ignores a second tap while saving
  String? _error;

  bool get _isLastStep => _step == _titles.length - 1;

  /// Equipment, height and weight, and the photo can stay empty.
  bool get _hasAnswer => switch (_step) {
    0 => _goal != null,
    1 => _level != null,
    2 => _place != null,
    4 => _days != null,
    _ => true,
  };

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _goBack() => setState(() {
    _step--;
    _error = null;
  });

  void _goNext() {
    // Only the height and weight step has a form to check
    final form = _formKey.currentState;
    if (form != null && !form.validate()) return;
    setState(() => _step++);
  }

  Future<void> _pickPhoto() async {
    try {
      final photo = await pickProfilePhoto(context);
      if (photo == null || !mounted) return;
      setState(() {
        _photo = photo;
        _error = null;
      });
    } catch (error) {
      debugPrint('Picking a photo failed: $error');
      if (!mounted) return;
      setState(() => _error = 'Could not open the camera or photos.');
    }
  }

  Future<void> _finish() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _error = null;
    });

    // After the save, AuthGate shows Home instead of this screen
    final error = await _save();
    if (error == null || !mounted) return;
    setState(() {
      _isBusy = false;
      _error = error;
    });
  }

  /// Returns null when everything is saved, or the message to show.
  /// The profile goes last, because saving it closes the questions.
  Future<String?> _save() async {
    if (!await _saveWeeklyGoal()) return ref.read(goalsProvider).error;
    if (!await _saveWeight()) return ref.read(weightLogsProvider).error;

    final old = ref.read(profileProvider)!;
    return ref
        .read(profileProvider.notifier)
        .save(
          Profile(
            id: old.id,
            fullName: old.fullName,
            birthDate: old.birthDate,
            heightCm: int.tryParse(_heightController.text) ?? old.heightCm,
            fitnessGoal: _goal,
            level: _level,
            avatarUrl: old.avatarUrl,
          ),
          photo: _photo,
        );
  }

  /// Adds the weekly workouts goal, or changes the one the user has.
  Future<bool> _saveWeeklyGoal() async {
    final notifier = ref.read(goalsProvider.notifier);
    await notifier.load();
    final goals = ref.read(goalsProvider);
    if (goals.error != null) return false;

    final target = double.parse(_days!);
    for (final goal in goals.items) {
      if (goal.type == GoalType.weeklyWorkouts) {
        return notifier.editItem(
          Goal(id: goal.id, type: goal.type, target: target),
        );
      }
    }
    return notifier.addItem(
      Goal(type: GoalType.weeklyWorkouts, target: target),
    );
  }

  /// Saves today's weight, when the user typed one.
  Future<bool> _saveWeight() async {
    final weight = double.tryParse(_weightController.text);
    if (weight == null) return true;

    final notifier = ref.read(weightLogsProvider.notifier);
    await notifier.load();
    if (ref.read(weightLogsProvider).error != null) return false;
    return notifier.addItem(
      WeightLog(weightKg: weight, logDate: DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // The phone's back button goes one question back
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_isBusy) _goBack();
      },
      child: Scaffold(
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                key: ValueKey(_step), // every question starts at the top
                child: Column(
                  children: [
                    _buildHeader(),
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: _buildQuestion(),
                    ),
                  ],
                ),
              ),
            ),
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: _buildButtons(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final textTheme = Theme.of(context).textTheme;

    return HomeHeader(
      color: AppColors.blue,
      laneColor: AppColors.blueLane,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Step ${_step + 1} of ${_titles.length}',
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.blueTint,
                  ),
                ),
              ),
              TextButton(
                onPressed: _isBusy
                    ? null
                    : () => ref.read(questionsSkippedProvider.notifier).skip(),
                style: TextButton.styleFrom(foregroundColor: AppColors.surface),
                child: const Text('Skip'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: (_step + 1) / _titles.length,
            color: AppColors.orange,
            backgroundColor: AppColors.blueLane,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 20),
          Text(
            _titles[_step],
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
        ],
      ),
    );
  }

  /// The question of the current step.
  Widget _buildQuestion() {
    return switch (_step) {
      0 => _buildOptions(goalOptions, _goal, (value) => _goal = value),
      1 => _buildOptions(levelOptions, _level, (value) => _level = value),
      2 => _buildOptions(placeOptions, _place, (value) {
        _place = value;
        // Saved now, because the next step shows the equipment of this place
        ref.read(equipmentProvider.notifier).choose(value);
      }),
      3 => const EquipmentPicker(),
      4 => _buildOptions(daysOptions, _days, (value) => _days = value),
      5 => _buildBodyForm(),
      _ => PhotoQuestion(
        profile:
            ref.watch(profileProvider) ?? const Profile(id: '', fullName: ''),
        photo: _photo,
        onPick: _isBusy ? null : _pickPhoto,
        onRemove: _isBusy ? null : () => setState(() => _photo = null),
      ),
    };
  }

  Widget _buildOptions(
    List<Option> options,
    String? selected,
    ValueChanged<String> onSelect,
  ) {
    return Column(
      spacing: 12,
      children: [
        for (final option in options)
          OptionCard(
            icon: option.icon,
            title: option.title,
            detail: option.detail,
            isSelected: option.value == selected,
            onTap: () => setState(() => onSelect(option.value)),
          ),
      ],
    );
  }

  Widget _buildBodyForm() {
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'You can leave these empty and add them later.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          TextFormField(
            controller: _heightController,
            enabled: !_isBusy,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            validator: checkHeight,
            decoration: const InputDecoration(
              labelText: 'Height',
              suffixText: 'cm',
            ),
          ),
          TextFormField(
            controller: _weightController,
            enabled: !_isBusy,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              // Up to 3 digits, then at most one decimal, such as 62.5
              FilteringTextInputFormatter.allow(RegExp(r'^\d{0,3}(\.\d?)?')),
            ],
            validator: (text) {
              final typed = text ?? '';
              return typed.isEmpty ? null : checkWeight(double.tryParse(typed));
            },
            decoration: const InputDecoration(
              labelText: 'Weight',
              suffixText: 'kg',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_isLastStep)
          SubmitButton(
            label: 'Finish',
            isBusy: _isBusy,
            error: _error,
            onPressed: _finish,
          )
        else
          AppButton(label: 'Next', onPressed: _hasAnswer ? _goNext : null),
        if (_step > 0)
          TextButton(
            onPressed: _isBusy ? null : _goBack,
            child: const Text('Back'),
          ),
      ],
    );
  }
}

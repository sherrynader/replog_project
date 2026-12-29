import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/equipment_rules.dart';
import '../notifiers/my_equipment_notifier.dart';
import 'app_button.dart';
import 'option_card.dart';

const _details = {
  'dumbbell': 'For curls, raises and presses',
  'barbell': 'For squats, rows and the bench press',
  'pull-up': 'For pull-ups and knee raises',
  'cable': 'For pulldowns and seated rows',
  'machine': 'Such as the leg press',
  'bench': 'For bench dips',
};

/// The equipment as cards. Many can be chosen, and each tap is saved.
class EquipmentPicker extends ConsumerWidget {
  const EquipmentPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mine = ref.watch(myEquipmentProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Text(
          'Choose all that you have. Exercises without equipment are always '
          'included.',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        for (final item in equipmentNames.entries)
          OptionCard(
            icon: mine.contains(item.key)
                ? Icons.check_circle_rounded
                : Icons.circle_outlined,
            title: item.value,
            detail: _details[item.key]!,
            isSelected: mine.contains(item.key),
            onTap: () =>
                ref.read(myEquipmentProvider.notifier).toggle(item.key),
          ),
      ],
    );
  }
}

/// Opens the same cards over a page, to change the equipment later.
Future<void> showEquipmentSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // as tall as the cards need
    useSafeArea: true,
    showDragHandle: true,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Flexible(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: EquipmentPicker(),
          ),
        ),
        SafeArea(
          top: false,
          minimum: const EdgeInsets.all(20),
          child: AppButton(
            label: 'Done',
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ],
    ),
  );
}

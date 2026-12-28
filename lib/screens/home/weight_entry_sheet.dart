import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_dates.dart';
import '../../core/progress_stats.dart';
import '../../models/weight_log.dart';
import '../../notifiers/weight_notifier.dart';
import 'delete_weight_dialog.dart';
import 'home_colors.dart';
import 'home_theme.dart';

/// Opens the sheet: empty for a new weight, or filled to edit [existing].
Future<void> showWeightEntrySheet(BuildContext context, [WeightLog? existing]) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet move above the keyboard
    backgroundColor: HomeColors.background,
    // The theme goes around the sheet, so its dialogs use it too
    builder: (context) =>
        HomeTheme(child: WeightEntrySheet(existing: existing)),
  );
}

/// The bottom sheet for adding, editing or deleting a weight.
class WeightEntrySheet extends ConsumerStatefulWidget {
  const WeightEntrySheet({super.key, this.existing});

  final WeightLog? existing;

  @override
  ConsumerState<WeightEntrySheet> createState() => _WeightEntrySheetState();
}

class _WeightEntrySheetState extends ConsumerState<WeightEntrySheet> {
  final _formKey = GlobalKey<FormState>();
  final _weightController = TextEditingController();
  DateTime _date = DateTime.now();
  String? _error;
  bool _isBusy = false; // ignores a second tap while saving

  @override
  void initState() {
    super.initState();

    final existing = widget.existing;
    if (existing != null) {
      _weightController.text = formatKg(existing.weightKg);
      _date = existing.logDate;
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(), // no future dates
    );
    if (picked == null || !mounted) return;
    setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (_isBusy || !_formKey.currentState!.validate()) return;

    final existing = widget.existing;
    final log = WeightLog(
      id: existing?.id,
      userId: existing?.userId,
      weightKg: double.parse(_weightController.text),
      logDate: _date,
    );
    final notifier = ref.read(weightLogsProvider.notifier);
    await _run(
      () => existing == null ? notifier.addItem(log) : notifier.editItem(log),
    );
  }

  Future<void> _delete() async {
    if (_isBusy) return;

    final isConfirmed = await showDialog<bool>(
      context: context,
      builder: (context) => const DeleteWeightDialog(),
    );
    if (isConfirmed != true || !mounted) return;

    await _run(
      () => ref
          .read(weightLogsProvider.notifier)
          .deleteItem(widget.existing!.id!),
    );
  }

  /// Closes the sheet when [change] succeeds, else shows why it did not.
  Future<void> _run(Future<bool> Function() change) async {
    setState(() {
      _isBusy = true;
      _error = null;
    });
    final isDone = await change();
    if (!mounted) return;

    if (isDone) {
      Navigator.pop(context);
      return;
    }
    setState(() {
      _isBusy = false;
      _error = ref.read(weightLogsProvider).error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isNew = widget.existing == null;

    return SingleChildScrollView(
      // The bottom inset is the height of the keyboard
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isNew ? 'New weight' : 'Edit weight',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildWeightField(),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_rounded),
              label: Text(formatDate(_date)),
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isBusy ? null : _save,
              child: const Text('Save weight'),
            ),
            if (!isNew)
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: _isBusy ? null : _delete,
                child: const Text('Delete weight'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeightField() {
    return TextFormField(
      controller: _weightController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
        LengthLimitingTextInputFormatter(5),
      ],
      decoration: const InputDecoration(labelText: 'Weight', suffixText: 'kg'),
      validator: (value) => checkWeight(double.tryParse(value ?? '')),
    );
  }
}

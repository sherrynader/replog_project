import 'package:flutter/material.dart';

import '../core/password_rules.dart';

/// The password rules. Each one gets a check as soon as the text follows it.
class PasswordChecklist extends StatelessWidget {
  const PasswordChecklist({super.key, required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    // Rebuilds only this list while the user types
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) => Column(
        spacing: 4,
        children: [
          for (final rule in passwordRules)
            _buildRule(context, rule.label, rule.isMet(value.text)),
        ],
      ),
    );
  }

  Widget _buildRule(BuildContext context, String label, bool isMet) {
    final colors = Theme.of(context).colorScheme;
    final color = isMet ? colors.primary : colors.onSurfaceVariant;

    // Screen readers say the rule, and whether it is checked
    return MergeSemantics(
      child: Semantics(
        checked: isMet,
        child: Row(
          children: [
            Icon(
              isMet ? Icons.check_circle_rounded : Icons.circle_outlined,
              size: 20,
              color: color,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

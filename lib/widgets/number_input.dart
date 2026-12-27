import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';

/// A tinted box with a number to type and a small label under it.
class NumberInput extends StatelessWidget {
  const NumberInput({
    super.key,
    required this.controller,
    required this.label,
    required this.validator,
    this.allowDecimal = false,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String? value) validator;
  final bool allowDecimal;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: TextFormField(
        controller: controller,
        validator: validator,
        // Flutter shows the error in the same place as the label
        errorBuilder: (context, error) {
          return _buildSmallText(error, textTheme, AppColors.error);
        },
        textAlign: TextAlign.center,
        textInputAction: TextInputAction.next,
        keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
            RegExp(allowDecimal ? '[0-9.]' : '[0-9]'),
          ),
          LengthLimitingTextInputFormatter(allowDecimal ? 6 : 3),
        ],
        style: textTheme.titleLarge,
        decoration: InputDecoration(
          isDense: true,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.only(top: 8),
          helper: _buildSmallText(label, textTheme, AppColors.muted),
        ),
      ),
    );
  }

  Widget _buildSmallText(String text, TextTheme textTheme, Color color) {
    return SizedBox(
      width: double.infinity,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: textTheme.bodyMedium?.copyWith(color: color),
      ),
    );
  }
}

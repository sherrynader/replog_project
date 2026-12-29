import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// One tab in the bottom bar. The open one turns white and shows its name.
class BottomBarItem extends StatelessWidget {
  const BottomBarItem({
    super.key,
    required this.icon,
    required this.name,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String name;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // Read as one button, such as "Home, selected"
    return Semantics(
      button: true,
      selected: isSelected,
      label: name,
      onTap: onTap,
      excludeSemantics: true,
      child: Tooltip(
        message: name,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 48,
            // 12 around a lone icon makes it 48 wide, enough to tap
            padding: EdgeInsets.symmetric(horizontal: isSelected ? 8 : 12),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.surface : AppColors.ink,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  color: isSelected ? AppColors.ink : AppColors.blueTint,
                ),
                if (isSelected) ...[
                  const SizedBox(width: 4),
                  Flexible(
                    // Shrinks a long name instead of overflowing
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        name,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(color: AppColors.ink),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

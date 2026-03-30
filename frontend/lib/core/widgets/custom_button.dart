import 'package:flutter/material.dart';

import '../constants/colors.dart';
import 'loading_indicator.dart';

enum ButtonVariant { primary, secondary, ghost, danger }

class CustomButton extends StatelessWidget {
  const CustomButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
    this.variant = ButtonVariant.primary,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;
  final ButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final buttonChild = AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      child: isLoading
          ? const SizedBox(
              key: ValueKey('loading'),
              width: 22,
              height: 22,
              child: LoadingIndicator(strokeWidth: 2.6),
            )
          : Row(
              key: const ValueKey('label'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18),
                  const SizedBox(width: 8),
                ],
                Flexible(child: Text(label)),
              ],
            ),
    );

    final child = switch (variant) {
      ButtonVariant.primary => FilledButton(
        onPressed: isLoading ? null : onPressed,
        child: buttonChild,
      ),
      ButtonVariant.secondary => OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Theme.of(context).colorScheme.surface,
        ),
        child: buttonChild,
      ),
      ButtonVariant.ghost => TextButton(
        onPressed: isLoading ? null : onPressed,
        child: buttonChild,
      ),
      ButtonVariant.danger => FilledButton(
        onPressed: isLoading ? null : onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.crimson,
          foregroundColor: Colors.white,
        ),
        child: buttonChild,
      ),
    };

    if (!expand) {
      return child;
    }

    return SizedBox(width: double.infinity, child: child);
  }
}

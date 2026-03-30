import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/widgets/loading_indicator.dart';

class SosButtonWidget extends StatelessWidget {
  const SosButtonWidget.compact({
    required this.onTap,
    this.isLoading = false,
    super.key,
  }) : compact = true,
       label = 'SOS';

  const SosButtonWidget.hero({
    required this.onTap,
    required this.label,
    this.isLoading = false,
    super.key,
  }) : compact = false;

  final VoidCallback? onTap;
  final String label;
  final bool compact;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(compact ? 24 : 999);
    final size = compact ? const Size(74, 74) : const Size(220, 220);

    return Hero(
      tag: 'suraksha-sos',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: borderRadius,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: size.width,
            height: size.height,
            decoration: BoxDecoration(
              gradient: AppColors.dangerGradient,
              borderRadius: borderRadius,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryRed.withValues(alpha: 0.34),
                  blurRadius: compact ? 20 : 36,
                  offset: const Offset(0, 18),
                ),
              ],
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.22),
                width: 1.2,
              ),
            ),
            child: Center(
              child: isLoading
                  ? const SizedBox(
                      width: 34,
                      height: 34,
                      child: LoadingIndicator(),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1.3,
                              ),
                        ),
                        if (!compact) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Tap to alert help',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.8),
                                ),
                          ),
                        ],
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../state/providers/map_provider.dart';

class RouteSafetyWidget extends StatelessWidget {
  const RouteSafetyWidget({required this.routeSuggestion, super.key});

  final SafeRouteSuggestion routeSuggestion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  routeSuggestion.title,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.scoreToColor(
                    routeSuggestion.safetyScore,
                  ).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${routeSuggestion.safetyScore.toStringAsFixed(0)} safe',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: AppColors.scoreToColor(routeSuggestion.safetyScore),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(routeSuggestion.summary, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.timelapse_rounded, size: 18),
              const SizedBox(width: 8),
              Text(routeSuggestion.eta, style: theme.textTheme.bodyLarge),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: routeSuggestion.checkpoints
                .map(
                  (checkpoint) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      checkpoint,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

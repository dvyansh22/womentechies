import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../state/providers/map_provider.dart';

class HeatmapLayer extends StatelessWidget {
  const HeatmapLayer({required this.hotspots, super.key});

  final List<MapHotspot> hotspots;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Stack(
          children: hotspots.map((hotspot) {
            final left = _normalizedX(hotspot.longitude) * constraints.maxWidth;
            final top = _normalizedY(hotspot.latitude) * constraints.maxHeight;
            final bubbleColor = AppColors.scoreToColor(hotspot.riskScore);

            return Positioned(
              left: left - 34,
              top: top - 34,
              child: Column(
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: bubbleColor.withValues(alpha: 0.16),
                      border: Border.all(
                        color: bubbleColor.withValues(alpha: 0.8),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: bubbleColor.withValues(alpha: 0.28),
                          blurRadius: 22,
                          spreadRadius: 8,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      hotspot.riskScore.toStringAsFixed(0),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: bubbleColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      hotspot.title,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.midnight,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  double _normalizedX(double longitude) {
    return (((longitude - 77.58) / 0.08).clamp(0.12, 0.88) as num).toDouble();
  }

  double _normalizedY(double latitude) {
    final raw = 1 - ((latitude - 12.95) / 0.05);
    return (raw.clamp(0.14, 0.82) as num).toDouble();
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/loading_indicator.dart';
import '../../state/providers/map_provider.dart';
import 'heatmap_layer.dart';
import 'route_safety_widget.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MapProvider>().loadMapData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<MapProvider>();

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
        children: [
          Text('Safety Map', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Heatmap overlays, route confidence, and hotspot awareness in one view.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          Container(
            height: 320,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF101B33),
                  Color(0xFF163158),
                  Color(0xFF1B4B6C),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _MapGridPainter(
                      gridColor: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ),
                if (provider.hotspots.isNotEmpty)
                  Positioned.fill(
                    child: HeatmapLayer(hotspots: provider.hotspots),
                  ),
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            'Google Maps adapter ready',
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (provider.isLoading)
                  const Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: LoadingIndicator(),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (provider.routeSuggestion != null)
            RouteSafetyWidget(routeSuggestion: provider.routeSuggestion!),
          const SizedBox(height: 20),
          Text('Unsafe zone watch', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          ...provider.hotspots.map(
            (hotspot) => Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 22,
                    child: Text(
                      hotspot.riskScore.toStringAsFixed(0),
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(hotspot.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(
                          hotspot.subtitle,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MapGridPainter extends CustomPainter {
  _MapGridPainter({required this.gridColor});

  final Color gridColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = gridColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    const gap = 32.0;
    for (double x = 0; x < size.width; x += gap) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += gap) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _MapGridPainter oldDelegate) {
    return oldDelegate.gridColor != gridColor;
  }
}

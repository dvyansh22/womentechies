import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/services/location_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../routes/app_routes.dart';
import '../sos/sos_button_widget.dart';

class LiveTrackingScreen extends StatefulWidget {
  const LiveTrackingScreen({super.key});

  @override
  State<LiveTrackingScreen> createState() => _LiveTrackingScreenState();
}

class _LiveTrackingScreenState extends State<LiveTrackingScreen> {
  final LocationService _locationService = LocationService();

  StreamSubscription<UserLocation>? _subscription;
  Timer? _autoStopTimer;
  Duration _selectedDuration = const Duration(minutes: 15);
  UserLocation? _currentLocation;
  final List<UserLocation> _history = <UserLocation>[];
  bool _sharing = false;

  @override
  void dispose() {
    _subscription?.cancel();
    _autoStopTimer?.cancel();
    super.dispose();
  }

  Future<void> _startSharing() async {
    await _subscription?.cancel();
    _autoStopTimer?.cancel();

    final initialLocation = await _locationService.getCurrentLocation();
    if (!mounted) {
      return;
    }

    setState(() {
      _sharing = true;
      _currentLocation = initialLocation;
      _history
        ..clear()
        ..add(initialLocation);
    });

    _subscription = _locationService.watchLocation().listen((location) {
      if (!mounted) {
        return;
      }

      setState(() {
        _currentLocation = location;
        _history.insert(0, location);
        if (_history.length > 6) {
          _history.removeLast();
        }
      });
    });

    _autoStopTimer = Timer(_selectedDuration, _stopSharing);
  }

  Future<void> _stopSharing() async {
    await _subscription?.cancel();
    _autoStopTimer?.cancel();
    if (!mounted) {
      return;
    }
    setState(() => _sharing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Live tracking')),
      floatingActionButton: SosButtonWidget.compact(
        onTap: () => Navigator.pushNamed(context, AppRoutes.sos),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share real-time location with your trusted circle and stop automatically after a fixed duration.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Duration', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children:
                        [
                              const Duration(minutes: 15),
                              const Duration(minutes: 30),
                              const Duration(minutes: 60),
                            ]
                            .map(
                              (duration) => ChoiceChip(
                                label: Text(
                                  AppHelpers.formatDuration(duration),
                                ),
                                selected: _selectedDuration == duration,
                                onSelected: (_) => setState(() {
                                  _selectedDuration = duration;
                                }),
                              ),
                            )
                            .toList(),
                  ),
                  const SizedBox(height: 18),
                  _sharing
                      ? CustomButton(
                          label: 'Stop sharing',
                          icon: Icons.stop_circle_outlined,
                          onPressed: _stopSharing,
                          variant: ButtonVariant.danger,
                        )
                      : CustomButton(
                          label: 'Start live sharing',
                          icon: Icons.play_arrow_rounded,
                          onPressed: _startSharing,
                        ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Live status', style: theme.textTheme.titleLarge),
                  const SizedBox(height: 12),
                  Text(
                    _sharing ? 'Sharing now' : 'Tracking idle',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _currentLocation == null
                        ? 'No active location broadcast yet.'
                        : '${_currentLocation!.label} • ${_currentLocation!.latitude.toStringAsFixed(4)}, ${_currentLocation!.longitude.toStringAsFixed(4)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('Recent checkpoints', style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_history.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: const Text(
                  'Start sharing to see live movement updates.',
                ),
              )
            else
              ..._history.map(
                (location) => Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        child: Icon(Icons.location_on_rounded),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              location.label,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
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
      ),
    );
  }
}

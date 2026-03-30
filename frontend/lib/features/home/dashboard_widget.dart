import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/colors.dart';
import '../../core/utils/helpers.dart';
import '../../state/providers/auth_provider.dart';
import '../../state/providers/map_provider.dart';
import '../../state/providers/notification_provider.dart';

class DashboardWidget extends StatelessWidget {
  const DashboardWidget({
    required this.onMapTap,
    required this.onAlertsTap,
    required this.onReportTap,
    required this.onContactsTap,
    required this.onTrackingTap,
    super.key,
  });

  final VoidCallback onMapTap;
  final VoidCallback onAlertsTap;
  final VoidCallback onReportTap;
  final VoidCallback onContactsTap;
  final VoidCallback onTrackingTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();
    final mapProvider = context.watch<MapProvider>();
    final notificationProvider = context.watch<NotificationProvider>();
    final user = authProvider.currentUser;
    final safetyScore = mapProvider.safetyScore?.score ?? 82;
    final recentAlerts = notificationProvider.notifications.take(2).toList();

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Suraksha',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppHelpers.greeting(DateTime.now())}, ${user?.fullName.split(' ').first ?? 'there'}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  gradient: AppColors.heroGradient,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Text(
                  user?.initials ?? 'SU',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.18),
                  blurRadius: 28,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pulse',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: safetyScore),
                  duration: const Duration(milliseconds: 900),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) {
                    return Text(
                      '${value.toStringAsFixed(0)}%',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  mapProvider.safetyScore?.zoneName ?? 'Bengaluru Central',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Your route confidence is holding steady. Keep live tracking on for late-evening commutes.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.82),
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InfoPill(
                      label: '${notificationProvider.unreadCount} live alerts',
                    ),
                    const _InfoPill(label: 'Trusted fallback ready'),
                    const _InfoPill(label: 'Realtime location armed'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Safety Grid', style: theme.textTheme.titleLarge),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 14,
            crossAxisSpacing: 14,
            shrinkWrap: true,
            childAspectRatio: 1.18,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _QuickActionCard(
                icon: Icons.flag_rounded,
                title: 'Report incident',
                subtitle: 'Share details with evidence.',
                onTap: onReportTap,
              ),
              _QuickActionCard(
                icon: Icons.route_rounded,
                title: 'Open safety map',
                subtitle: 'See hotspots and route scores.',
                onTap: onMapTap,
              ),
              _QuickActionCard(
                icon: Icons.group_rounded,
                title: 'Trusted contacts',
                subtitle: 'Manage your emergency circle.',
                onTap: onContactsTap,
              ),
              _QuickActionCard(
                icon: Icons.share_location_rounded,
                title: 'Live tracking',
                subtitle: 'Share real-time movement.',
                onTap: onTrackingTap,
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mapProvider.routeSuggestion?.title ?? 'Start safer commute',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  mapProvider.routeSuggestion?.summary ??
                      'Surface the cleanest path with lighting, crowds, and checkpoints balanced in one route.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onMapTap,
                  icon: const Icon(Icons.navigation_rounded),
                  label: const Text('Open route safety'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text('Recent alerts', style: theme.textTheme.titleLarge),
              ),
              TextButton(onPressed: onAlertsTap, child: const Text('See all')),
            ],
          ),
          const SizedBox(height: 12),
          if (recentAlerts.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.dividerColor),
              ),
              child: const Text('Your alert stream is clear right now.'),
            )
          else
            ...recentAlerts.map(
              (alert) => Container(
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
                      backgroundColor: Theme.of(
                        context,
                      ).colorScheme.primary.withValues(alpha: 0.1),
                      child: Icon(
                        Icons.notifications_active_rounded,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(alert.title, style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text(
                            alert.message,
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(26),
      child: Ink(
        decoration: BoxDecoration(
          gradient: AppColors.cardGlow,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: theme.dividerColor),
        ),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
              child: Icon(icon, color: theme.colorScheme.primary),
            ),
            const Spacer(),
            Text(title, style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: theme.textTheme.bodyMedium,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
      ),
      child: Text(
        label,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: Colors.white),
      ),
    );
  }
}

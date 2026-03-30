import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/notification_service.dart';
import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/loading_indicator.dart';
import '../../state/providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NotificationProvider>().loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<NotificationProvider>();

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Alerts', style: theme.textTheme.headlineMedium),
              ),
              CustomButton(
                label: 'Mark all read',
                onPressed: provider.notifications.isEmpty
                    ? null
                    : () {
                        provider.markAllRead();
                      },
                expand: false,
                variant: ButtonVariant.secondary,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Warnings, updates, and trusted-circle activity land here.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 18),
          if (provider.isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(
                child: SizedBox(
                  width: 34,
                  height: 34,
                  child: LoadingIndicator(),
                ),
              ),
            )
          else if (provider.notifications.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: theme.dividerColor),
              ),
              child: const Text('No active alerts right now.'),
            )
          else
            ...provider.notifications.map(
              (notification) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: notification.isRead
                        ? theme.dividerColor
                        : theme.colorScheme.primary.withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: _backgroundFor(notification.type),
                      child: Icon(
                        _iconFor(notification),
                        color: _foregroundFor(notification.type),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            notification.title,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            notification.message,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Text(
                                AppHelpers.formatRelativeTime(
                                  notification.createdAt,
                                ),
                                style: theme.textTheme.labelLarge,
                              ),
                              if (notification.ctaLabel != null) ...[
                                const SizedBox(width: 12),
                                Text(
                                  notification.ctaLabel!,
                                  style: theme.textTheme.labelLarge?.copyWith(
                                    color: theme.colorScheme.primary,
                                  ),
                                ),
                              ],
                            ],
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

  IconData _iconFor(SafetyNotification notification) {
    switch (notification.type) {
      case 'success':
        return Icons.verified_rounded;
      case 'warning':
        return Icons.warning_amber_rounded;
      default:
        return Icons.notifications_active_rounded;
    }
  }

  Color _backgroundFor(String type) {
    switch (type) {
      case 'success':
        return Colors.green.withValues(alpha: 0.12);
      case 'warning':
        return Colors.orange.withValues(alpha: 0.14);
      default:
        return Colors.blue.withValues(alpha: 0.12);
    }
  }

  Color _foregroundFor(String type) {
    switch (type) {
      case 'success':
        return Colors.green;
      case 'warning':
        return Colors.orange.shade800;
      default:
        return Colors.blue.shade700;
    }
  }
}

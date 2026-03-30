import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/helpers.dart';
import '../../core/widgets/custom_button.dart';
import '../../state/providers/sos_provider.dart';
import 'sos_button_widget.dart';

class SosScreen extends StatelessWidget {
  const SosScreen({super.key});

  Future<void> _trigger(BuildContext context) async {
    final provider = context.read<SosProvider>();
    final success = await provider.triggerEmergency();
    if (!context.mounted) {
      return;
    }

    if (success && provider.statusMessage != null) {
      AppHelpers.showAppSnackBar(context, provider.statusMessage!);
      return;
    }

    if (provider.errorMessage != null) {
      AppHelpers.showAppSnackBar(
        context,
        provider.errorMessage!,
        isError: true,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<SosProvider>();

    final heroLabel = provider.isCountingDown
        ? '${provider.remainingSeconds}'
        : provider.isLoading
        ? 'Sending'
        : 'SOS';

    return Scaffold(
      appBar: AppBar(title: const Text('Emergency SOS')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'One touch, rapid response.',
              style: theme.textTheme.headlineMedium,
            ),
            const SizedBox(height: 10),
            Text(
              'Suraksha will share your latest location with the backend and your trusted circle.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 28),
            Center(
              child: SosButtonWidget.hero(
                onTap: () => _trigger(context),
                label: heroLabel,
                isLoading: provider.isLoading,
              ),
            ),
            const SizedBox(height: 18),
            if (provider.isCountingDown)
              Center(
                child: CustomButton(
                  label: 'Cancel countdown',
                  onPressed: provider.cancelPendingTrigger,
                  expand: false,
                  variant: ButtonVariant.secondary,
                ),
              ),
            const SizedBox(height: 24),
            SwitchListTile.adaptive(
              value: provider.countdownEnabled,
              contentPadding: EdgeInsets.zero,
              title: const Text('Enable safety countdown'),
              subtitle: const Text('Adds a short pause before triggering SOS.'),
              onChanged: provider.toggleCountdown,
            ),
            if (provider.countdownEnabled) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [3, 5, 10]
                    .map(
                      (seconds) => ChoiceChip(
                        label: Text('$seconds sec'),
                        selected: provider.countdownSeconds == seconds,
                        onSelected: (_) =>
                            provider.setCountdownSeconds(seconds),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 12),
            SwitchListTile.adaptive(
              value: provider.sendSmsFallback,
              contentPadding: EdgeInsets.zero,
              title: const Text('SMS fallback'),
              subtitle: const Text(
                'Notify primary contacts if network is weak.',
              ),
              onChanged: provider.toggleSmsFallback,
            ),
            const SizedBox(height: 20),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What happens next', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 14),
                  _SosStep(
                    icon: Icons.location_searching_rounded,
                    title: 'Live location is captured instantly',
                    subtitle:
                        'Backend payload includes timestamp and coordinates.',
                  ),
                  const SizedBox(height: 12),
                  _SosStep(
                    icon: Icons.sms_rounded,
                    title: 'Fallback SMS is queued for trusted contacts',
                    subtitle:
                        'Primary contacts get your emergency context first.',
                  ),
                  const SizedBox(height: 12),
                  _SosStep(
                    icon: Icons.support_agent_rounded,
                    title: 'Safety timeline stays ready for follow-up',
                    subtitle:
                        'Use incident reporting if you need to attach evidence.',
                  ),
                ],
              ),
            ),
            if (provider.lastLocation != null ||
                provider.statusMessage != null) ...[
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latest activation',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (provider.statusMessage != null)
                      Text(
                        provider.statusMessage!,
                        style: theme.textTheme.bodyMedium,
                      ),
                    if (provider.lastLocation != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        '${provider.lastLocation!.label} • ${provider.lastLocation!.latitude.toStringAsFixed(4)}, ${provider.lastLocation!.longitude.toStringAsFixed(4)}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: provider.markSafe,
                      icon: const Icon(Icons.verified_user_outlined),
                      label: const Text('Mark safe'),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SosStep extends StatelessWidget {
  const _SosStep({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: Theme.of(
            context,
          ).colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

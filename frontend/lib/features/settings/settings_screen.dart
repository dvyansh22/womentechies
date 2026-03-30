import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/services/storage_service.dart';
import '../../core/widgets/custom_button.dart';
import '../../routes/app_routes.dart';
import '../../state/providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;
  bool _privacyMode = true;
  bool _anonymousReports = true;
  bool _liveTrackingShare = true;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadSettings());
  }

  Future<void> _loadSettings() async {
    final storage = StorageService.instance;
    final notificationsEnabled = await storage.getBoolPreference(
      StorageService.notificationPreferenceKey,
      defaultValue: true,
    );
    final privacyMode = await storage.getBoolPreference(
      StorageService.privacyModeKey,
      defaultValue: true,
    );
    final anonymousReports = await storage.getBoolPreference(
      StorageService.anonymousReportsKey,
      defaultValue: true,
    );
    final liveTrackingShare = await storage.getBoolPreference(
      StorageService.liveTrackingShareKey,
      defaultValue: true,
    );

    if (!mounted) {
      return;
    }

    setState(() {
      _notificationsEnabled = notificationsEnabled;
      _privacyMode = privacyMode;
      _anonymousReports = anonymousReports;
      _liveTrackingShare = liveTrackingShare;
      _loading = false;
    });
  }

  Future<void> _togglePreference(String key, bool value) async {
    await StorageService.instance.setBoolPreference(key, value);
  }

  Future<void> _logout() async {
    await context.read<AuthProvider>().signOut();
    if (!mounted) {
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;

    return SafeArea(
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
        children: [
          Text('Profile', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(22),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    user?.initials ?? 'SU',
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? 'Suraksha Member',
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        user?.email.isNotEmpty == true
                            ? user!.email
                            : user?.phone ?? '',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Preferences', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                if (_loading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else ...[
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _notificationsEnabled,
                    title: const Text('Push alerts'),
                    subtitle: const Text(
                      'Warnings, updates, and trusted circle activity.',
                    ),
                    onChanged: (value) {
                      setState(() => _notificationsEnabled = value);
                      _togglePreference(
                        StorageService.notificationPreferenceKey,
                        value,
                      );
                    },
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _privacyMode,
                    title: const Text('Privacy mode'),
                    subtitle: const Text(
                      'Minimise visible personal details in shared views.',
                    ),
                    onChanged: (value) {
                      setState(() => _privacyMode = value);
                      _togglePreference(StorageService.privacyModeKey, value);
                    },
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _anonymousReports,
                    title: const Text('Anonymous reporting'),
                    subtitle: const Text(
                      'Default incident reports to anonymous.',
                    ),
                    onChanged: (value) {
                      setState(() => _anonymousReports = value);
                      _togglePreference(
                        StorageService.anonymousReportsKey,
                        value,
                      );
                    },
                  ),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    value: _liveTrackingShare,
                    title: const Text('Share live tracking details'),
                    subtitle: const Text(
                      'Sync checkpoints to trusted contacts during active sessions.',
                    ),
                    onChanged: (value) {
                      setState(() => _liveTrackingShare = value);
                      _togglePreference(
                        StorageService.liveTrackingShareKey,
                        value,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: theme.dividerColor),
            ),
            child: ValueListenableBuilder<ThemeMode>(
              valueListenable: StorageService.instance.themeModeNotifier,
              builder: (context, themeMode, _) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Appearance', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _ThemeChip(
                          label: 'System',
                          selected: themeMode == ThemeMode.system,
                          onTap: () => StorageService.instance.updateThemeMode(
                            ThemeMode.system,
                          ),
                        ),
                        _ThemeChip(
                          label: 'Light',
                          selected: themeMode == ThemeMode.light,
                          onTap: () => StorageService.instance.updateThemeMode(
                            ThemeMode.light,
                          ),
                        ),
                        _ThemeChip(
                          label: 'Dark',
                          selected: themeMode == ThemeMode.dark,
                          onTap: () => StorageService.instance.updateThemeMode(
                            ThemeMode.dark,
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: theme.dividerColor),
            ),
            child: Column(
              children: [
                CustomButton(
                  label: 'Manage trusted contacts',
                  icon: Icons.group_rounded,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.contacts),
                  variant: ButtonVariant.secondary,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Open live tracking',
                  icon: Icons.share_location_rounded,
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.liveTracking),
                  variant: ButtonVariant.secondary,
                ),
                const SizedBox(height: 12),
                CustomButton(
                  label: 'Log out',
                  icon: Icons.logout_rounded,
                  onPressed: _logout,
                  variant: ButtonVariant.danger,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ThemeChip extends StatelessWidget {
  const _ThemeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

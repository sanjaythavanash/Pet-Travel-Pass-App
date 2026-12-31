import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_page_container.dart';

/// Local-only Settings, privacy explanation, and Help/About screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
    this.extraDataManagementSection,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;
  final Widget? extraDataManagementSection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings & Help')),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth + 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Appearance', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Theme mode', style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(
                            value: ThemeMode.system,
                            icon: Icon(Icons.brightness_auto_outlined),
                            label: Text('System'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.light,
                            icon: Icon(Icons.light_mode_outlined),
                            label: Text('Light'),
                          ),
                          ButtonSegment(
                            value: ThemeMode.dark,
                            icon: Icon(Icons.dark_mode_outlined),
                            label: Text('Dark'),
                          ),
                        ],
                        selected: {themeMode},
                        onSelectionChanged: (values) {
                          if (values.isNotEmpty) {
                            onThemeModeChanged(values.first);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              if (extraDataManagementSection != null) ...[
                const SizedBox(height: AppSpacing.xl),
                extraDataManagementSection!,
              ],
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Privacy & offline storage',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: const [
                    ListTile(
                      leading: Icon(Icons.offline_pin_outlined),
                      title: Text('100% local & offline-first'),
                      subtitle: Text(
                        'Your pet profiles, health records, documents, and trips stay on this device or browser profile. No cloud server, account login, or external database is used.',
                      ),
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.privacy_tip_outlined),
                      title: Text('Important disclaimer'),
                      subtitle: Text(AppConstants.passDisclaimer),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text('Help & About', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: const Text('How to use PetTravelPass'),
                      subtitle: const Text(
                        'Add your pets, record vaccinations and travel document expiry dates, then plan trips with checklists to track readiness offline.',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.devices_outlined),
                      title: const Text('Platform notes (Android & Web)'),
                      subtitle: const Text(
                        'Both Android and Web store records locally. Clearing browser storage removes web data, so keep regular JSON backups once exported.',
                      ),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('About ${AppConstants.appName}'),
                      subtitle: const Text(
                        'Version 1.0.0 • Offline-first Flutter app',
                      ),
                      onTap: () {
                        showAboutDialog(
                          context: context,
                          applicationName: AppConstants.appName,
                          applicationVersion: '1.0.0',
                          applicationIcon: const Icon(
                            Icons.pets_rounded,
                            size: 36,
                          ),
                          children: const [
                            Text(AppConstants.appTagline),
                            SizedBox(height: AppSpacing.sm),
                            Text(AppConstants.passDisclaimer),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

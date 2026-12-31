import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../services/backup_service.dart';
import '../../../shared/widgets/app_page_container.dart';

/// Local-only Settings, backup/restore data management, privacy & Help/About.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  Future<void> _showExportDialog(BuildContext context) async {
    final controller = AppScope.of(context);
    final jsonText = BackupService.encode(
      pets: controller.pets,
      healthRecords: controller.healthRecords,
      documents: controller.documents,
      trips: controller.trips,
      checklistItems: controller.checklistItems,
    );

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Export local JSON backup'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: SelectableText(
              jsonText,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.copy_outlined),
            label: const Text('Copy JSON'),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: jsonText));
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Backup JSON copied to clipboard.'),
                  ),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<void> _showImportDialog(BuildContext context) async {
    final textCtrl = TextEditingController();
    var replaceExisting = false;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Import JSON backup'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: textCtrl,
                    maxLines: 8,
                    decoration: const InputDecoration(
                      labelText: 'Paste backup JSON',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: replaceExisting,
                    onChanged: (v) =>
                        setState(() => replaceExisting = v ?? false),
                    title: const Text('Replace existing local data'),
                    subtitle: const Text(
                      'Leave unchecked to merge records safely.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Validate & import'),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true || !context.mounted) {
      textCtrl.dispose();
      return;
    }

    try {
      final snapshot = BackupService.decodeAndValidate(textCtrl.text);
      await AppScope.of(context).importSnapshot(
        pets: snapshot.pets,
        healthRecords: snapshot.healthRecords,
        documents: snapshot.documents,
        trips: snapshot.trips,
        checklistItems: snapshot.checklistItems,
        replaceExisting: replaceExisting,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Imported ${snapshot.pets.length} pets and ${snapshot.trips.length} trips.',
            ),
          ),
        );
      }
    } on BackupValidationException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Import rejected: ${error.message}')),
        );
      }
    } finally {
      textCtrl.dispose();
    }
  }

  Future<void> _confirmClearAll(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all local data?'),
        content: const Text(
          'This permanently deletes all pets, health records, travel documents, trips, and checklists from this device or browser.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (ok == true && context.mounted) {
      await AppScope.of(context).clearAllLocalData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All local data cleared.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.maybeOf(context);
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
              if (controller != null) ...[
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Local data management',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.storage_outlined),
                        title: const Text('Stored locally on this device'),
                        subtitle: Text(
                          '${controller.pets.length} pets • ${controller.healthRecords.length} health records • ${controller.documents.length} documents • ${controller.trips.length} trips',
                        ),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.download_outlined),
                        title: const Text('Export JSON backup'),
                        subtitle: const Text(
                          'Copy all offline records as validated JSON.',
                        ),
                        onTap: () => _showExportDialog(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.upload_outlined),
                        title: const Text('Import JSON backup'),
                        subtitle: const Text(
                          'Validate and merge or replace from a JSON backup.',
                        ),
                        onTap: () => _showImportDialog(context),
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.auto_awesome_outlined),
                        title: const Text('Load sample data'),
                        subtitle: const Text(
                          'Add example pets, records, and a trip locally.',
                        ),
                        onTap: () async {
                          await controller.loadDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sample data added locally.'),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: Icon(
                          Icons.delete_forever_outlined,
                          color: theme.colorScheme.error,
                        ),
                        title: Text(
                          'Clear all local data',
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                        subtitle: const Text(
                          'Permanently delete all locally saved records.',
                        ),
                        onTap: () => _confirmClearAll(context),
                      ),
                    ],
                  ),
                ),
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
                    const ListTile(
                      leading: Icon(Icons.help_outline),
                      title: Text('How to use PetTravelPass'),
                      subtitle: Text(
                        'Add your pets, record vaccinations and travel document expiry dates, then plan trips with checklists to track readiness offline.',
                      ),
                    ),
                    const Divider(),
                    const ListTile(
                      leading: Icon(Icons.devices_outlined),
                      title: Text('Platform notes (Android & Web)'),
                      subtitle: Text(
                        'Android stores data in SQLite app storage; Web stores data in SQLite WASM / IndexedDB inside your browser profile. Export a JSON backup before clearing browser data.',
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

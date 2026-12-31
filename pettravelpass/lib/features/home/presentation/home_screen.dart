import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_destination.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';

/// Home dashboard UI presenting pet summaries, travel readiness, and quick
/// navigation actions using temporary sample data (before Phase 3 storage).
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.title,
    this.onNavigate,
    this.showSampleData = true,
  });

  final String title;
  final ValueChanged<AppDestination>? onNavigate;
  final bool showSampleData;

  void _go(AppDestination destination) {
    onNavigate?.call(destination);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _go(AppDestination.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= AppBreakpoints.medium;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WelcomeBanner(
                    onPlanTrip: () => _go(AppDestination.trips),
                    onViewPets: () => _go(AppDestination.pets),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (!showSampleData) ...[
                    Card(
                      child: EmptyStateView(
                        icon: Icons.pets_outlined,
                        title: 'Start your travel pass',
                        message: 'Add your first pet to track vaccinations, travel documents, and trip checklists offline.',
                        actionLabel: 'Go to Pets',
                        onAction: () => _go(AppDestination.pets),
                      ),
                    ),
                  ] else if (isWide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _UpcomingTripCard(
                            onOpenTrips: () => _go(AppDestination.trips),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          flex: 2,
                          child: _QuickActionsCard(onNavigate: _go),
                        ),
                      ],
                    ),
                  ] else ...[
                    _UpcomingTripCard(
                      onOpenTrips: () => _go(AppDestination.trips),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _QuickActionsCard(onNavigate: _go),
                  ],
                  if (showSampleData) ...[
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Pets overview (sample data)',
                      actionLabel: 'View all',
                      onAction: () => _go(AppDestination.pets),
                    ),
                    _PetSummaryGrid(onOpenPets: () => _go(AppDestination.pets)),
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Upcoming reminders (sample)',
                      actionLabel: 'Open Health',
                      onAction: () => _go(AppDestination.health),
                    ),
                    _ReminderSummaryCard(
                      onOpenHealth: () => _go(AppDestination.health),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    AppConstants.passDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({required this.onPlanTrip, required this.onViewPets});

  final VoidCallback onPlanTrip;
  final VoidCallback onViewPets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
      ),
      child: Wrap(
        spacing: AppSpacing.lg,
        runSpacing: AppSpacing.md,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const StatusBadge(
                  label: 'Offline-first',
                  tone: StatusTone.info,
                  icon: Icons.offline_pin_outlined,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Ready for your next journey together',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Keep pet profiles, health records, travel documents, and checklists organized on this device.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onPrimaryContainer.withValues(alpha: 0.85),
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              FilledButton.icon(
                onPressed: onPlanTrip,
                icon: const Icon(Icons.luggage_outlined),
                label: const Text('Plan a trip'),
              ),
              OutlinedButton.icon(
                onPressed: onViewPets,
                icon: const Icon(Icons.pets_outlined),
                label: const Text('View pets'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UpcomingTripCard extends StatelessWidget {
  const _UpcomingTripCard({required this.onOpenTrips});

  final VoidCallback onOpenTrips;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.flight_takeoff_rounded,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Next trip readiness',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const StatusBadge(label: '75% ready', tone: StatusTone.warning),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Coastal Weekend — Goa', style: theme.textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Car • Sample dates: Jan 18 – Jan 21 • Buddy (Golden Retriever)',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.badge,
              child: const LinearProgressIndicator(value: 0.75, minHeight: 8),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '6 of 8 checklist items complete',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                TextButton(
                  onPressed: onOpenTrips,
                  child: const Text('Open trip'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends StatelessWidget {
  const _QuickActionsCard({required this.onNavigate});

  final ValueChanged<AppDestination> onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Quick actions', style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                _QuickActionChip(
                  icon: Icons.pets_outlined,
                  label: 'Pets',
                  onTap: () => onNavigate(AppDestination.pets),
                ),
                _QuickActionChip(
                  icon: Icons.vaccines_outlined,
                  label: 'Vaccinations',
                  onTap: () => onNavigate(AppDestination.health),
                ),
                _QuickActionChip(
                  icon: Icons.description_outlined,
                  label: 'Documents',
                  onTap: () => onNavigate(AppDestination.health),
                ),
                _QuickActionChip(
                  icon: Icons.checklist_outlined,
                  label: 'Checklists',
                  onTap: () => onNavigate(AppDestination.trips),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: AppIconSizes.sm),
      label: Text(label),
      onPressed: onTap,
    );
  }
}

class _PetSummaryGrid extends StatelessWidget {
  const _PetSummaryGrid({required this.onOpenPets});

  final VoidCallback onOpenPets;

  @override
  Widget build(BuildContext context) {
    final samplePets = const [
      (
        name: 'Buddy',
        subtitle: 'Dog • Golden Retriever • 3 yrs',
        badge: 'Vaccines current',
        tone: StatusTone.success,
      ),
      (
        name: 'Luna',
        subtitle: 'Cat • British Shorthair • 2 yrs',
        badge: 'Checkup due soon',
        tone: StatusTone.warning,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= AppBreakpoints.compact ? 2 : 1;
        final itemWidth = columns == 1
            ? constraints.maxWidth
            : (constraints.maxWidth - AppSpacing.lg) / 2;

        return Wrap(
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.lg,
          children: [
            for (final pet in samplePets)
              SizedBox(
                width: itemWidth,
                child: Card(
                  child: ListTile(
                    onTap: onOpenPets,
                    leading: CircleAvatar(
                      child: Text(pet.name.characters.first),
                    ),
                    title: Text(pet.name),
                    subtitle: Text(pet.subtitle),
                    trailing: StatusBadge(label: pet.badge, tone: pet.tone),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _ReminderSummaryCard extends StatelessWidget {
  const _ReminderSummaryCard({required this.onOpenHealth});

  final VoidCallback onOpenHealth;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.event_available_outlined),
            title: const Text('Rabies booster — Buddy'),
            subtitle: const Text('Sample record • Valid until Aug 2027'),
            trailing: const StatusBadge(
              label: 'Valid',
              tone: StatusTone.success,
            ),
            onTap: onOpenHealth,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.warning_amber_rounded),
            title: const Text('Fit-to-travel certificate — Luna'),
            subtitle: const Text('Sample reminder • Recommended before trip'),
            trailing: const StatusBadge(
              label: 'Due soon',
              tone: StatusTone.warning,
            ),
            onTap: onOpenHealth,
          ),
        ],
      ),
    );
  }
}

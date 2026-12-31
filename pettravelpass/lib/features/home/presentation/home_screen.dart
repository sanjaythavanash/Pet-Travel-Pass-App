import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/health_record.dart';
import '../../../data/models/pet.dart';
import '../../../shared/widgets/app_destination.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_badge.dart';
import '../../pets/presentation/pet_profile_screen.dart';

/// Live offline-backed home dashboard summarizing pets, trips, and alerts.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.title, this.onNavigate});

  final String title;
  final ValueChanged<AppDestination>? onNavigate;

  void _go(AppDestination destination) {
    onNavigate?.call(destination);
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final pets = controller.pets;
    final trips = controller.trips;
    final alertCount = controller.upcomingAlertCount();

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
                    petCount: pets.length,
                    tripCount: trips.length,
                    alertCount: alertCount,
                    onPlanTrip: () => _go(AppDestination.trips),
                    onViewPets: () => _go(AppDestination.pets),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  if (pets.isEmpty) ...[
                    Card(
                      child: EmptyStateView(
                        icon: Icons.pets_outlined,
                        title: 'Start your travel pass',
                        message: 'Add your first pet to track vaccinations, travel documents, and trip checklists offline, or load sample data to explore.',
                        actionLabel: 'Add your first pet',
                        onAction: () => _go(AppDestination.pets),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Center(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await controller.loadDemoData();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sample data loaded locally.'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.auto_awesome_outlined),
                        label: const Text('Load sample data to explore'),
                      ),
                    ),
                  ] else if (isWide) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: _NextTripCard(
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
                    _NextTripCard(onOpenTrips: () => _go(AppDestination.trips)),
                    const SizedBox(height: AppSpacing.lg),
                    _QuickActionsCard(onNavigate: _go),
                  ],
                  if (pets.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Your pets',
                      actionLabel: 'View all',
                      onAction: () => _go(AppDestination.pets),
                    ),
                    _PetSummaryGrid(pets: pets.take(4).toList()),
                    const SizedBox(height: AppSpacing.xl),
                    SectionHeader(
                      title: 'Health & expiry alerts',
                      actionLabel: 'Open Health',
                      onAction: () => _go(AppDestination.health),
                    ),
                    _AlertsCard(onOpenHealth: () => _go(AppDestination.health)),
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
  const _WelcomeBanner({
    required this.petCount,
    required this.tripCount,
    required this.alertCount,
    required this.onPlanTrip,
    required this.onViewPets,
  });

  final int petCount;
  final int tripCount;
  final int alertCount;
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
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xs,
                  children: [
                    const StatusBadge(
                      label: 'Offline-first',
                      tone: StatusTone.info,
                      icon: Icons.offline_pin_outlined,
                    ),
                    StatusBadge(
                      label: '$petCount pets',
                      tone: StatusTone.neutral,
                    ),
                    StatusBadge(
                      label: '$tripCount trips',
                      tone: StatusTone.neutral,
                    ),
                    if (alertCount > 0)
                      StatusBadge(
                        label: '$alertCount alerts',
                        tone: StatusTone.warning,
                      ),
                  ],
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
                  'All pet profiles, health records, travel documents, and checklists stay stored locally on this device.',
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

class _NextTripCard extends StatelessWidget {
  const _NextTripCard({required this.onOpenTrips});

  final VoidCallback onOpenTrips;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final theme = Theme.of(context);
    final trip = controller.trips.firstOrNull;

    if (trip == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Upcoming trip', style: theme.textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              const Text('No trips planned yet. Start one with a checklist.'),
              const SizedBox(height: AppSpacing.md),
              FilledButton.tonalIcon(
                onPressed: onOpenTrips,
                icon: const Icon(Icons.add),
                label: const Text('Create trip'),
              ),
            ],
          ),
        ),
      );
    }

    final items = controller.checklistForTrip(trip.id);
    final done = items.where((i) => i.isCompleted).length;
    final progress = controller.tripProgress(trip.id);
    final pct = (progress * 100).round();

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
                StatusBadge(
                  label: '$pct% ready',
                  tone: pct == 100 ? StatusTone.success : StatusTone.warning,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              '${trip.title} — ${trip.destination}',
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${trip.travelMode} • ${ModelDates.formatDisplay(trip.startDate)} – ${ModelDates.formatDisplay(trip.endDate)} • ${controller.petNameById(trip.petId)}',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: AppRadii.badge,
              child: LinearProgressIndicator(value: progress, minHeight: 8),
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '$done of ${items.length} checklist items complete',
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
                ActionChip(
                  avatar: const Icon(
                    Icons.pets_outlined,
                    size: AppIconSizes.sm,
                  ),
                  label: const Text('Pets'),
                  onPressed: () => onNavigate(AppDestination.pets),
                ),
                ActionChip(
                  avatar: const Icon(
                    Icons.vaccines_outlined,
                    size: AppIconSizes.sm,
                  ),
                  label: const Text('Health'),
                  onPressed: () => onNavigate(AppDestination.health),
                ),
                ActionChip(
                  avatar: const Icon(
                    Icons.luggage_outlined,
                    size: AppIconSizes.sm,
                  ),
                  label: const Text('Trips'),
                  onPressed: () => onNavigate(AppDestination.trips),
                ),
                ActionChip(
                  avatar: const Icon(
                    Icons.settings_outlined,
                    size: AppIconSizes.sm,
                  ),
                  label: const Text('Backups'),
                  onPressed: () => onNavigate(AppDestination.settings),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PetSummaryGrid extends StatelessWidget {
  const _PetSummaryGrid({required this.pets});

  final List<Pet> pets;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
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
            for (final pet in pets)
              SizedBox(
                width: itemWidth,
                child: Card(
                  child: ListTile(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PetProfileScreen(petId: pet.id),
                        ),
                      );
                    },
                    leading: CircleAvatar(
                      child: Text(pet.name.characters.first.toUpperCase()),
                    ),
                    title: Text(pet.name),
                    subtitle: Text(
                      '${pet.species} • ${pet.breed ?? 'Breed not set'}',
                    ),
                    trailing: StatusBadge(
                      label:
                          controller.healthRecords
                              .where((r) => r.petId == pet.id)
                              .any(
                                (r) =>
                                    r.statusAt() == ExpiryStatus.expired ||
                                    r.statusAt() == ExpiryStatus.dueSoon,
                              )
                          ? 'Review'
                          : 'Ready',
                      tone:
                          controller.healthRecords
                              .where((r) => r.petId == pet.id)
                              .any(
                                (r) =>
                                    r.statusAt() == ExpiryStatus.expired ||
                                    r.statusAt() == ExpiryStatus.dueSoon,
                              )
                          ? StatusTone.warning
                          : StatusTone.success,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.onOpenHealth});

  final VoidCallback onOpenHealth;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final alerts =
        <(String title, String subtitle, StatusTone tone, String badge)>[];

    for (final r in controller.healthRecords) {
      final status = r.statusAt();
      if (status == ExpiryStatus.expired || status == ExpiryStatus.dueSoon) {
        alerts.add((
          '${r.title} — ${controller.petNameById(r.petId)}',
          'Expiry: ${ModelDates.formatDisplay(r.expiryDate)}',
          status == ExpiryStatus.expired
              ? StatusTone.danger
              : StatusTone.warning,
          status == ExpiryStatus.expired ? 'Expired' : 'Due soon',
        ));
      }
    }
    for (final d in controller.documents) {
      final status = d.statusAt();
      if (status == ExpiryStatus.expired || status == ExpiryStatus.dueSoon) {
        alerts.add((
          '${d.title} — ${controller.petNameById(d.petId)}',
          'Expiry: ${ModelDates.formatDisplay(d.expiryDate)}',
          status == ExpiryStatus.expired
              ? StatusTone.danger
              : StatusTone.warning,
          status == ExpiryStatus.expired ? 'Expired' : 'Due soon',
        ));
      }
    }

    if (alerts.isEmpty) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.verified_outlined),
          title: const Text('All recorded dates look clear'),
          subtitle: const Text('No upcoming expiries in the next 30 days.'),
          onTap: onOpenHealth,
        ),
      );
    }

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < alerts.length; i++) ...[
            ListTile(
              leading: const Icon(Icons.warning_amber_rounded),
              title: Text(alerts[i].$1),
              subtitle: Text(alerts[i].$2),
              trailing: StatusBadge(label: alerts[i].$4, tone: alerts[i].$3),
              onTap: onOpenHealth,
            ),
            if (i < alerts.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}

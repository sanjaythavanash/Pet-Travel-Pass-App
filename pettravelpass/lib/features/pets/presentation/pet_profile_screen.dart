import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/health_record.dart';
import '../../../data/models/pet.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/status_badge.dart';
import 'pet_form_screen.dart';

/// Displays a persisted pet's identity, owner details, and travel pass card.
class PetProfileScreen extends StatelessWidget {
  const PetProfileScreen({super.key, required this.petId});

  final String petId;

  Future<void> _confirmDelete(BuildContext context, Pet pet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Delete ${pet.name}?'),
        content: const Text(
          'This will also remove all health records, travel documents, trips, and checklists linked to this pet from local storage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await AppScope.of(context).deletePet(pet.id);
      if (context.mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${pet.name} removed from local storage.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final pet = controller.pets.where((p) => p.id == petId).firstOrNull;
    if (pet == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pet profile')),
        body: const Center(child: Text('Pet not found.')),
      );
    }

    final healthRecords = controller.healthRecords
        .where((r) => r.petId == pet.id)
        .toList();
    final hasIssue = healthRecords.any(
      (r) =>
          r.statusAt() == ExpiryStatus.expired ||
          r.statusAt() == ExpiryStatus.dueSoon,
    );
    final docsCount = controller.documents
        .where((d) => d.petId == pet.id)
        .length;
    final tripsCount = controller.trips.where((t) => t.petId == pet.id).length;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          IconButton(
            tooltip: 'Edit pet',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PetFormScreen(initialPet: pet),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete pet',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, pet),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth + 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.xl),
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.7),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(AppRadii.xl),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 32,
                          backgroundColor: scheme.primary,
                          foregroundColor: scheme.onPrimary,
                          child: Text(
                            pet.name.characters.first.toUpperCase(),
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: scheme.onPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pet.name,
                                style: theme.textTheme.headlineSmall?.copyWith(
                                  color: scheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(
                                '${pet.species} • ${pet.breed ?? 'Breed not specified'}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: scheme.onPrimaryContainer.withValues(
                                    alpha: 0.85,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label: hasIssue ? 'Review needed' : 'Ready',
                          tone: hasIssue
                              ? StatusTone.warning
                              : StatusTone.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        StatusBadge(
                          label: '${healthRecords.length} health records',
                          tone: StatusTone.info,
                        ),
                        StatusBadge(
                          label: '$docsCount documents',
                          tone: StatusTone.info,
                        ),
                        StatusBadge(
                          label: '$tripsCount trips',
                          tone: StatusTone.info,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'DIGITAL PET TRAVEL PASS',
                      style: theme.textTheme.labelSmall?.copyWith(
                        letterSpacing: 1.0,
                        color: scheme.onPrimaryContainer.withValues(
                          alpha: 0.75,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      AppConstants.passDisclaimer,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onPrimaryContainer.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: Text(
                        'Pet details',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.pets_outlined,
                      label: 'Species',
                      value: pet.species,
                    ),
                    _DetailRow(
                      icon: Icons.category_outlined,
                      label: 'Breed',
                      value: pet.breed ?? 'Not added',
                    ),
                    _DetailRow(
                      icon: Icons.cake_outlined,
                      label: 'Age / Date of birth',
                      value: pet.dateOfBirth == null
                          ? 'Not added'
                          : '${pet.ageSummary} (${ModelDates.formatDisplay(pet.dateOfBirth)})',
                    ),
                    _DetailRow(
                      icon: Icons.monitor_weight_outlined,
                      label: 'Weight',
                      value: pet.weightKg == null
                          ? 'Not added'
                          : '${pet.weightKg!.toStringAsFixed(1)} kg',
                    ),
                    _DetailRow(
                      icon: Icons.qr_code_2_outlined,
                      label: 'Microchip ID',
                      value: pet.microchipId ?? 'Not added',
                    ),
                    if (pet.photoRef != null && pet.photoRef!.isNotEmpty)
                      _DetailRow(
                        icon: Icons.image_outlined,
                        label: 'Photo reference',
                        value: pet.photoRef!,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.lg,
                        AppSpacing.sm,
                      ),
                      child: Text(
                        'Owner details',
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    const Divider(),
                    _DetailRow(
                      icon: Icons.person_outline,
                      label: 'Owner name',
                      value: pet.ownerName ?? 'Not added',
                    ),
                    _DetailRow(
                      icon: Icons.phone_outlined,
                      label: 'Emergency contact',
                      value: pet.ownerPhone ?? 'Not added',
                    ),
                  ],
                ),
              ),
              if (pet.notes != null && pet.notes!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Travel notes',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(pet.notes!, style: theme.textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      subtitle: Text(value),
    );
  }
}

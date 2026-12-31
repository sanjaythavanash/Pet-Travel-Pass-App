import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/status_badge.dart';
import 'pet_sample_data.dart';

/// Displays a pet's identity, owner details, and digital travel pass preview.
class PetProfileScreen extends StatelessWidget {
  const PetProfileScreen({super.key, required this.pet, this.onEdit});

  final SamplePet pet;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(pet.name),
        actions: [
          if (onEdit != null)
            IconButton(
              tooltip: 'Edit pet',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth + 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Digital Travel Pass preview card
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
                          label: pet.vaccinesCurrent
                              ? 'Vaccines current'
                              : 'Review needed',
                          tone: pet.vaccinesCurrent
                              ? StatusTone.success
                              : StatusTone.warning,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'DIGITAL PET TRAVEL PASS • SAMPLE',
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
                          : '${pet.ageSummary} (${_formatDate(pet.dateOfBirth!)})',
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

  static String _formatDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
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

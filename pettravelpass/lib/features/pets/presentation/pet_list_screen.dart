import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';
import 'pet_form_screen.dart';
import 'pet_profile_screen.dart';
import 'pet_sample_data.dart';

/// Responsive pet directory showing populated, loading, or empty states.
class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key, this.pets, this.isLoading = false});

  final List<SamplePet>? pets;
  final bool isLoading;

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  late List<SamplePet> _items;

  @override
  void initState() {
    super.initState();
    _items = List<SamplePet>.from(widget.pets ?? kSamplePets);
  }

  Future<void> _openAddPet() async {
    final created = await Navigator.of(context).push<SamplePet>(
      MaterialPageRoute<SamplePet>(builder: (_) => const PetFormScreen()),
    );
    if (created != null && mounted) {
      setState(() => _items.add(created));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${created.name} added in memory (temporary UI state).',
          ),
        ),
      );
    }
  }

  Future<void> _openProfile(SamplePet pet) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (profileContext) => PetProfileScreen(
          pet: pet,
          onEdit: () async {
            final updated = await Navigator.of(profileContext).push<SamplePet>(
              MaterialPageRoute<SamplePet>(
                builder: (_) => PetFormScreen(initialPet: pet),
              ),
            );
            if (updated != null && mounted) {
              setState(() {
                final idx = _items.indexWhere((e) => e.id == updated.id);
                if (idx >= 0) _items[idx] = updated;
              });
              if (profileContext.mounted) {
                Navigator.of(profileContext).pop();
              }
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pets')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPet,
        icon: const Icon(Icons.add),
        label: const Text('Add pet'),
      ),
      body: widget.isLoading
          ? const _PetsLoadingView()
          : _items.isEmpty
          ? EmptyStateView(
              icon: Icons.pets_outlined,
              title: 'No pets added yet',
              message: 'Create a profile for your dog, cat, or other companion to manage health records and trips.',
              actionLabel: 'Add pet',
              onAction: _openAddPet,
            )
          : SingleChildScrollView(
              child: AppPageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sample pet profiles (local database added in Phase 3)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = AppBreakpoints.gridColumnsForWidth(
                          constraints.maxWidth,
                        );
                        final itemWidth = columns == 1
                            ? constraints.maxWidth
                            : (constraints.maxWidth -
                                      (AppSpacing.lg * (columns - 1))) /
                                  columns;

                        return Wrap(
                          spacing: AppSpacing.lg,
                          runSpacing: AppSpacing.lg,
                          children: [
                            for (final pet in _items)
                              SizedBox(
                                width: itemWidth,
                                child: _PetCard(
                                  pet: pet,
                                  onTap: () => _openProfile(pet),
                                ),
                              ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _PetCard extends StatelessWidget {
  const _PetCard({required this.pet, required this.onTap});

  final SamplePet pet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: scheme.primaryContainer,
                    foregroundColor: scheme.onPrimaryContainer,
                    child: Text(
                      pet.name.characters.first.toUpperCase(),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          pet.name,
                          style: theme.textTheme.titleMedium,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${pet.species} • ${pet.breed ?? 'Breed not set'}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  StatusBadge(
                    label: pet.vaccinesCurrent
                        ? 'Vaccines current'
                        : 'Checkup due',
                    tone: pet.vaccinesCurrent
                        ? StatusTone.success
                        : StatusTone.warning,
                  ),
                  StatusBadge(label: pet.ageSummary, tone: StatusTone.neutral),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PetsLoadingView extends StatelessWidget {
  const _PetsLoadingView();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return AppPageContainer(
      child: Column(
        children: [
          for (var i = 0; i < 3; i++) ...[
            Container(
              height: 112,
              decoration: BoxDecoration(
                color: color,
                borderRadius: AppRadii.card,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ],
      ),
    );
  }
}

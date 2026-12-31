import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/health_record.dart';
import '../../../data/models/pet.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';
import 'pet_form_screen.dart';
import 'pet_profile_screen.dart';

/// Persisted pet directory with local search, species filter, and sorting.
class PetListScreen extends StatefulWidget {
  const PetListScreen({super.key});

  @override
  State<PetListScreen> createState() => _PetListScreenState();
}

class _PetListScreenState extends State<PetListScreen> {
  final _searchCtrl = TextEditingController();
  String _speciesFilter = 'All';
  bool _sortNewest = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Pet> _applyFilters(List<Pet> source) {
    final query = _searchCtrl.text.trim().toLowerCase();
    final filtered = source.where((pet) {
      if (_speciesFilter != 'All' && pet.species != _speciesFilter) {
        return false;
      }
      if (query.isEmpty) return true;
      return pet.name.toLowerCase().contains(query) ||
          (pet.breed?.toLowerCase().contains(query) ?? false) ||
          (pet.microchipId?.toLowerCase().contains(query) ?? false);
    }).toList();

    filtered.sort(
      (a, b) => _sortNewest
          ? b.updatedAt.compareTo(a.updatedAt)
          : a.name.toLowerCase().compareTo(b.name.toLowerCase()),
    );
    return filtered;
  }

  void _openAddPet() {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PetFormScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final allPets = controller.pets;
    final filtered = _applyFilters(allPets);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pets'),
        actions: [
          IconButton(
            tooltip: _sortNewest
                ? 'Sort alphabetically'
                : 'Sort recently updated',
            icon: const Icon(Icons.sort_rounded),
            onPressed: () => setState(() => _sortNewest = !_sortNewest),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddPet,
        icon: const Icon(Icons.add),
        label: const Text('Add pet'),
      ),
      body: allPets.isEmpty
          ? EmptyStateView(
              icon: Icons.pets_outlined,
              title: 'No pets added yet',
              message: 'Create a profile for your companion to manage health records, travel documents, and trips offline.',
              actionLabel: 'Add pet',
              onAction: _openAddPet,
            )
          : SingleChildScrollView(
              child: AppPageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _searchCtrl,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search by name, breed, or microchip',
                        suffixIcon: _searchCtrl.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Clear search',
                                icon: const Icon(Icons.clear),
                                onPressed: () =>
                                    setState(() => _searchCtrl.clear()),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        for (final species in const [
                          'All',
                          'Dog',
                          'Cat',
                          'Bird',
                          'Rabbit',
                          'Other',
                        ])
                          FilterChip(
                            label: Text(species),
                            selected: _speciesFilter == species,
                            onSelected: (_) =>
                                setState(() => _speciesFilter = species),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching pets',
                        message: 'Try adjusting your search or filter.',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() {
                          _searchCtrl.clear();
                          _speciesFilter = 'All';
                        }),
                      )
                    else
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
                              for (final pet in filtered)
                                SizedBox(
                                  width: itemWidth,
                                  child: _PetCard(
                                    pet: pet,
                                    hasAlert: controller.healthRecords
                                        .where((r) => r.petId == pet.id)
                                        .any(
                                          (r) =>
                                              r.statusAt() ==
                                                  ExpiryStatus.expired ||
                                              r.statusAt() ==
                                                  ExpiryStatus.dueSoon,
                                        ),
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              PetProfileScreen(petId: pet.id),
                                        ),
                                      );
                                    },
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
  const _PetCard({
    required this.pet,
    required this.hasAlert,
    required this.onTap,
  });

  final Pet pet;
  final bool hasAlert;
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
                    label: hasAlert ? 'Checkup due' : 'Records clear',
                    tone: hasAlert ? StatusTone.warning : StatusTone.success,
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

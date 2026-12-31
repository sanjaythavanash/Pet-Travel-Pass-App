import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/checklist_item.dart';
import '../../../data/models/pet.dart';
import '../../../data/models/trip.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';

/// Persisted trip planning and interactive travel checklist screen.
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  final _searchCtrl = TextEditingController();
  String _modeFilter = 'All';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openCreateTrip() {
    final controller = AppScope.of(context);
    if (controller.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a pet first before planning a trip.'),
        ),
      );
      return;
    }
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _TripFormScreen(pets: controller.pets),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = controller.trips.where((trip) {
      if (_modeFilter != 'All' && trip.travelMode != _modeFilter) return false;
      if (q.isEmpty) return true;
      return trip.title.toLowerCase().contains(q) ||
          trip.destination.toLowerCase().contains(q) ||
          controller.petNameById(trip.petId).toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTrip,
        icon: const Icon(Icons.add),
        label: const Text('Plan trip'),
      ),
      body: controller.trips.isEmpty
          ? EmptyStateView(
              icon: Icons.luggage_outlined,
              title: 'No trips planned',
              message: 'Plan a trip and track checklist readiness locally on this device.',
              actionLabel: 'Plan trip',
              onAction: _openCreateTrip,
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
                        hintText: 'Search by title, destination, or pet',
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
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.sm,
                      children: [
                        for (final mode in const [
                          'All',
                          'Car',
                          'Train',
                          'Flight',
                          'Bus',
                          'Other',
                        ])
                          FilterChip(
                            label: Text(mode),
                            selected: _modeFilter == mode,
                            onSelected: (_) =>
                                setState(() => _modeFilter = mode),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      EmptyStateView(
                        icon: Icons.search_off_rounded,
                        title: 'No matching trips',
                        message: 'Try clearing your search or travel mode.',
                        actionLabel: 'Clear filters',
                        onAction: () => setState(() {
                          _searchCtrl.clear();
                          _modeFilter = 'All';
                        }),
                      )
                    else
                      for (final trip in filtered) ...[
                        _TripCard(trip: trip),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                  ],
                ),
              ),
            ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final items = controller.checklistForTrip(trip.id);
    final done = items.where((i) => i.isCompleted).length;
    final progress = controller.tripProgress(trip.id);
    final pct = (progress * 100).round();
    final theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => TripDetailScreen(tripId: trip.id),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(trip.title, style: theme.textTheme.titleMedium),
                  ),
                  StatusBadge(
                    label: '$pct% ready',
                    tone: pct == 100
                        ? StatusTone.success
                        : pct >= 50
                        ? StatusTone.warning
                        : StatusTone.info,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${trip.destination} • ${trip.travelMode} • ${controller.petNameById(trip.petId)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${ModelDates.formatDisplay(trip.startDate)} to ${ModelDates.formatDisplay(trip.endDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadii.badge,
                child: LinearProgressIndicator(value: progress, minHeight: 8),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '$done of ${items.length} checklist items done',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TripDetailScreen extends StatefulWidget {
  const TripDetailScreen({super.key, required this.tripId});

  final String tripId;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  final _newItemCtrl = TextEditingController();

  @override
  void dispose() {
    _newItemCtrl.dispose();
    super.dispose();
  }

  Future<void> _addChecklistItem(String tripId, int nextOrder) async {
    final label = _newItemCtrl.text.trim();
    if (label.isEmpty) return;
    await AppScope.of(context).saveChecklistItem(
      ChecklistItem(
        id: 'chk-${DateTime.now().microsecondsSinceEpoch}',
        tripId: tripId,
        label: label,
        sortOrder: nextOrder,
      ),
    );
    _newItemCtrl.clear();
  }

  Future<void> _confirmDelete(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "${trip.title}"?'),
        content: const Text(
          'This removes the trip and its checklist from local storage.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      await AppScope.of(context).deleteTrip(trip.id);
      if (mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final trip = controller.trips
        .where((t) => t.id == widget.tripId)
        .firstOrNull;
    if (trip == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trip')),
        body: const Center(child: Text('Trip not found.')),
      );
    }

    final items = controller.checklistForTrip(trip.id);
    final progress = controller.tripProgress(trip.id);
    final pct = (progress * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: Text(trip.title),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push<void>(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      _TripFormScreen(pets: controller.pets, initialTrip: trip),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Delete trip',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(trip),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth + 120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              trip.destination,
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                          ),
                          StatusBadge(
                            label: '$pct% ready',
                            tone: pct == 100
                                ? StatusTone.success
                                : StatusTone.warning,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text('Travel mode: ${trip.travelMode}'),
                      Text('Pet: ${controller.petNameById(trip.petId)}'),
                      Text(
                        'Dates: ${ModelDates.formatDisplay(trip.startDate)} to ${ModelDates.formatDisplay(trip.endDate)}',
                      ),
                      if (trip.notes != null && trip.notes!.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(trip.notes!),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      ClipRRect(
                        borderRadius: AppRadii.badge,
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 8,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'Preparation checklist',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _newItemCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Add checklist item...',
                      ),
                      onSubmitted: (_) =>
                          _addChecklistItem(trip.id, items.length),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  FilledButton(
                    onPressed: () => _addChecklistItem(trip.id, items.length),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (items.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(AppSpacing.lg),
                    child: Text('No checklist items yet. Add one above.'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < items.length; i++) ...[
                        CheckboxListTile(
                          value: items[i].isCompleted,
                          title: Text(
                            items[i].label,
                            style: items[i].isCompleted
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  )
                                : null,
                          ),
                          secondary: IconButton(
                            tooltip: 'Remove item',
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () =>
                                controller.deleteChecklistItem(items[i].id),
                          ),
                          onChanged: (_) =>
                              controller.toggleChecklistItem(items[i]),
                        ),
                        if (i < items.length - 1) const Divider(),
                      ],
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

class _TripFormScreen extends StatefulWidget {
  const _TripFormScreen({required this.pets, this.initialTrip});

  final List<Pet> pets;
  final Trip? initialTrip;

  @override
  State<_TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<_TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _destinationCtrl;
  late final TextEditingController _notesCtrl;
  late String _mode;
  late String _petId;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTrip;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _destinationCtrl = TextEditingController(text: t?.destination ?? '');
    _notesCtrl = TextEditingController(text: t?.notes ?? '');
    _mode = t?.travelMode ?? 'Car';
    _petId = t?.petId ?? widget.pets.first.id;
    _startDate = t?.startDate ?? DateTime.now().add(const Duration(days: 7));
    _endDate = t?.endDate ?? DateTime.now().add(const Duration(days: 10));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final now = DateTime.now();
    final isNew = widget.initialTrip == null;
    final tripId =
        widget.initialTrip?.id ?? 'trip-${now.microsecondsSinceEpoch}';
    final trip = Trip(
      id: tripId,
      petId: _petId,
      title: _titleCtrl.text.trim(),
      destination: _destinationCtrl.text.trim(),
      travelMode: _mode,
      startDate: _startDate,
      endDate: _endDate,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: widget.initialTrip?.createdAt ?? now,
      updatedAt: now,
    );
    await AppScope.of(context).saveTrip(
      trip,
      initialItems: isNew
          ? [
              ChecklistItem(
                id: 'chk-$tripId-1',
                tripId: tripId,
                label: 'Pack vaccination records',
                sortOrder: 0,
              ),
              ChecklistItem(
                id: 'chk-$tripId-2',
                tripId: tripId,
                label: 'Confirm pet-friendly stay',
                sortOrder: 1,
              ),
              ChecklistItem(
                id: 'chk-$tripId-3',
                tripId: tripId,
                label: 'Pack food, water & carrier',
                sortOrder: 2,
              ),
            ]
          : null,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initialTrip == null ? 'Plan a trip' : 'Edit trip'),
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Trip title *'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a title.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _destinationCtrl,
                  decoration: const InputDecoration(labelText: 'Destination *'),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Enter a destination.'
                      : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _mode,
                  decoration: const InputDecoration(labelText: 'Travel mode'),
                  items: const ['Car', 'Train', 'Flight', 'Bus', 'Other']
                      .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _mode = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _petId,
                  decoration: const InputDecoration(labelText: 'Selected pet'),
                  items: widget.pets
                      .map(
                        (p) =>
                            DropdownMenuItem(value: p.id, child: Text(p.name)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _petId = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.date_range_outlined),
                      label: Text(
                        'Start: ${ModelDates.formatDisplay(_startDate)}',
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _startDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setState(() {
                            _startDate = picked;
                            if (_endDate.isBefore(_startDate)) {
                              _endDate = _startDate;
                            }
                          });
                        }
                      },
                    ),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined),
                      label: Text('End: ${ModelDates.formatDisplay(_endDate)}'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: _startDate,
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) setState(() => _endDate = picked);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Trip notes'),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save trip'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

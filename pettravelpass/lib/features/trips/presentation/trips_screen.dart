import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';
import 'trip_sample_data.dart';

/// Trip planning and travel readiness checklist UI (Phase 2 sample data).
class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key, this.initialTrips});

  final List<SampleTrip>? initialTrips;

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  late List<SampleTrip> _trips;

  @override
  void initState() {
    super.initState();
    _trips = List<SampleTrip>.from(widget.initialTrips ?? kSampleTrips);
  }

  Future<void> _openTripDetail(SampleTrip trip) async {
    final updated = await Navigator.of(context).push<SampleTrip>(
      MaterialPageRoute<SampleTrip>(
        builder: (_) => TripDetailScreen(trip: trip),
      ),
    );
    if (updated != null && mounted) {
      setState(() {
        final idx = _trips.indexWhere((t) => t.id == updated.id);
        if (idx >= 0) _trips[idx] = updated;
      });
    }
  }

  Future<void> _openCreateTrip() async {
    final created = await Navigator.of(context).push<SampleTrip>(
      MaterialPageRoute<SampleTrip>(builder: (_) => const TripFormScreen()),
    );
    if (created != null && mounted) {
      setState(() => _trips.add(created));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateTrip,
        icon: const Icon(Icons.add),
        label: const Text('Plan trip'),
      ),
      body: _trips.isEmpty
          ? EmptyStateView(
              icon: Icons.luggage_outlined,
              title: 'No trips planned',
              message: 'Create a trip to organize dates, travel mode, pet assignment, and your checklist.',
              actionLabel: 'Plan trip',
              onAction: _openCreateTrip,
            )
          : SingleChildScrollView(
              child: AppPageContainer(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Sample trips (local database added in Phase 3)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (final trip in _trips) ...[
                      _TripCard(trip: trip, onTap: () => _openTripDetail(trip)),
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
  const _TripCard({required this.trip, required this.onTap});

  final SampleTrip trip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pct = (trip.progress * 100).round();
    final tone = pct == 100
        ? StatusTone.success
        : pct >= 50
        ? StatusTone.warning
        : StatusTone.info;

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
                  Expanded(
                    child: Text(trip.title, style: theme.textTheme.titleMedium),
                  ),
                  StatusBadge(label: '$pct% ready', tone: tone),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${trip.destination} • ${trip.travelMode} • ${trip.petName}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxs),
              Text(
                '${trip.startDate} to ${trip.endDate}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              ClipRRect(
                borderRadius: AppRadii.badge,
                child: LinearProgressIndicator(
                  value: trip.progress,
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                '${trip.completedCount} of ${trip.checklist.length} checklist items done',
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
  const TripDetailScreen({super.key, required this.trip});

  final SampleTrip trip;

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late List<SampleChecklistItem> _items;

  @override
  void initState() {
    super.initState();
    _items = List<SampleChecklistItem>.from(widget.trip.checklist);
  }

  SampleTrip get _current => SampleTrip(
    id: widget.trip.id,
    title: widget.trip.title,
    destination: widget.trip.destination,
    travelMode: widget.trip.travelMode,
    petName: widget.trip.petName,
    startDate: widget.trip.startDate,
    endDate: widget.trip.endDate,
    notes: widget.trip.notes,
    checklist: _items,
  );

  @override
  Widget build(BuildContext context) {
    final trip = _current;
    final pct = (trip.progress * 100).round();

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.of(context).pop(trip);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(trip.title)),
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
                        Text('Pet: ${trip.petName}'),
                        Text('Dates: ${trip.startDate} to ${trip.endDate}'),
                        if (trip.notes != null && trip.notes!.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.sm),
                          Text(trip.notes!),
                        ],
                        const SizedBox(height: AppSpacing.md),
                        ClipRRect(
                          borderRadius: AppRadii.badge,
                          child: LinearProgressIndicator(
                            value: trip.progress,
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
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < _items.length; i++) ...[
                        CheckboxListTile(
                          value: _items[i].isDone,
                          title: Text(
                            _items[i].label,
                            style: _items[i].isDone
                                ? const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                  )
                                : null,
                          ),
                          onChanged: (checked) {
                            setState(() {
                              _items[i] = _items[i].copyWith(
                                isDone: checked ?? false,
                              );
                            });
                          },
                        ),
                        if (i < _items.length - 1) const Divider(),
                      ],
                    ],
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

class TripFormScreen extends StatefulWidget {
  const TripFormScreen({super.key});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _destinationCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _mode = 'Car';
  String _petName = 'Buddy';
  DateTime _startDate = DateTime.now().add(const Duration(days: 7));
  DateTime _endDate = DateTime.now().add(const Duration(days: 10));

  @override
  void dispose() {
    _titleCtrl.dispose();
    _destinationCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final trip = SampleTrip(
      id: 'trip-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      destination: _destinationCtrl.text.trim(),
      travelMode: _mode,
      petName: _petName,
      startDate: _fmt(_startDate),
      endDate: _fmt(_endDate),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      checklist: const [
        SampleChecklistItem(id: 'def-1', label: 'Pack vaccination records'),
        SampleChecklistItem(id: 'def-2', label: 'Confirm pet-friendly stay'),
        SampleChecklistItem(id: 'def-3', label: 'Pack food, water & carrier'),
      ],
    );
    Navigator.of(context).pop(trip);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Plan a trip')),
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
                  decoration: const InputDecoration(
                    labelText: 'Trip title *',
                    hintText: 'e.g. Mountain Retreat',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a title.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _destinationCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Destination *',
                    hintText: 'e.g. Ooty',
                  ),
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
                  initialValue: _petName,
                  decoration: const InputDecoration(labelText: 'Selected pet'),
                  items: const ['Buddy', 'Luna', 'Milo']
                      .map((p) => DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _petName = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.date_range_outlined),
                      label: Text('Start: ${_fmt(_startDate)}'),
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
                      label: Text('End: ${_fmt(_endDate)}'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _endDate,
                          firstDate: _startDate,
                          lastDate: DateTime(2035),
                        );
                        if (picked != null) {
                          setState(() => _endDate = picked);
                        }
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

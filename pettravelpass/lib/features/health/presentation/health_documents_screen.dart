import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';
import 'health_sample_data.dart';

/// Tabbed UI for pet health records and travel documents (Phase 2 sample UI).
class HealthDocumentsScreen extends StatefulWidget {
  const HealthDocumentsScreen({super.key, this.healthRecords, this.documents});

  final List<SampleHealthEntry>? healthRecords;
  final List<SampleHealthEntry>? documents;

  @override
  State<HealthDocumentsScreen> createState() => _HealthDocumentsScreenState();
}

class _HealthDocumentsScreenState extends State<HealthDocumentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showDetailsDialog(SampleHealthEntry entry) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(entry.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StatusBadge(label: entry.statusLabel, tone: entry.statusTone),
            const SizedBox(height: AppSpacing.md),
            Text('Pet: ${entry.petName}'),
            Text('Category: ${entry.category}'),
            Text('Date: ${entry.dateLabel ?? 'Not specified'}'),
            Text('Expiry: ${entry.expiryLabel ?? 'No expiry date'}'),
            if (entry.notes != null && entry.notes!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(entry.notes!),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAddPlaceholderMessage() {
    final area = _tabController.index == 0 ? 'health record' : 'document';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Adding a $area is connected to local SQLite in Phase 4.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = widget.healthRecords ?? kSampleHealthRecords;
    final docs = widget.documents ?? kSampleDocuments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health & Documents'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.vaccines_outlined), text: 'Health Records'),
            Tab(icon: Icon(Icons.description_outlined), text: 'Documents'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddPlaceholderMessage,
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _EntriesListView(
            entries: records,
            emptyIcon: Icons.medical_services_outlined,
            emptyTitle: 'No health records yet',
            emptyMessage: 'Add vaccinations, vet visits, and medications to keep everything ready offline.',
            onTap: _showDetailsDialog,
            onAdd: _showAddPlaceholderMessage,
          ),
          _EntriesListView(
            entries: docs,
            emptyIcon: Icons.folder_open_outlined,
            emptyTitle: 'No travel documents yet',
            emptyMessage: 'Keep certificate details, permits, and microchip records accessible without internet.',
            onTap: _showDetailsDialog,
            onAdd: _showAddPlaceholderMessage,
          ),
        ],
      ),
    );
  }
}

class _EntriesListView extends StatelessWidget {
  const _EntriesListView({
    required this.entries,
    required this.emptyIcon,
    required this.emptyTitle,
    required this.emptyMessage,
    required this.onTap,
    required this.onAdd,
  });

  final List<SampleHealthEntry> entries;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptyMessage;
  final ValueChanged<SampleHealthEntry> onTap;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return EmptyStateView(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
        actionLabel: 'Add entry',
        onAction: onAdd,
      );
    }

    return SingleChildScrollView(
      child: AppPageContainer(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = AppBreakpoints.gridColumnsForWidth(
              constraints.maxWidth,
            );
            final itemWidth = columns == 1
                ? constraints.maxWidth
                : (constraints.maxWidth - (AppSpacing.lg * (columns - 1))) /
                      columns;

            return Wrap(
              spacing: AppSpacing.lg,
              runSpacing: AppSpacing.lg,
              children: [
                for (final entry in entries)
                  SizedBox(
                    width: itemWidth,
                    child: Card(
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onTap(entry),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Text(
                                      entry.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  StatusBadge(
                                    label: entry.statusLabel,
                                    tone: entry.statusTone,
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                '${entry.petName} • ${entry.category}',
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                              const SizedBox(height: AppSpacing.sm),
                              Wrap(
                                spacing: AppSpacing.md,
                                runSpacing: AppSpacing.xs,
                                children: [
                                  Text(
                                    'Date: ${entry.dateLabel ?? 'Not set'}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                  Text(
                                    'Expiry: ${entry.expiryLabel ?? 'None'}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

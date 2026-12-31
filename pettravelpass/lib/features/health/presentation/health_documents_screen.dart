import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/health_record.dart';
import '../../../data/models/pet.dart';
import '../../../data/models/travel_document.dart';
import '../../../shared/widgets/app_page_container.dart';
import '../../../shared/widgets/empty_state_view.dart';
import '../../../shared/widgets/status_badge.dart';

/// Persisted Health Records and Travel Documents screen with search & filters.
class HealthDocumentsScreen extends StatefulWidget {
  const HealthDocumentsScreen({super.key});

  @override
  State<HealthDocumentsScreen> createState() => _HealthDocumentsScreenState();
}

class _HealthDocumentsScreenState extends State<HealthDocumentsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _searchCtrl = TextEditingController();
  String _statusFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  StatusTone _toneFor(ExpiryStatus status) => switch (status) {
    ExpiryStatus.valid => StatusTone.success,
    ExpiryStatus.dueSoon => StatusTone.warning,
    ExpiryStatus.expired => StatusTone.danger,
    ExpiryStatus.noExpiry => StatusTone.neutral,
  };

  String _labelFor(ExpiryStatus status) => switch (status) {
    ExpiryStatus.valid => 'Valid',
    ExpiryStatus.dueSoon => 'Due soon',
    ExpiryStatus.expired => 'Expired',
    ExpiryStatus.noExpiry => 'No expiry',
  };

  bool _matchesFilter(
    String title,
    String category,
    String petName,
    ExpiryStatus status,
  ) {
    if (_statusFilter != 'All' && _labelFor(status) != _statusFilter) {
      return false;
    }
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        category.toLowerCase().contains(q) ||
        petName.toLowerCase().contains(q);
  }

  Future<void> _openHealthForm({HealthRecord? existing}) async {
    final controller = AppScope.of(context);
    if (controller.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a pet first before adding records.')),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _HealthRecordFormScreen(
          pets: controller.pets,
          initialRecord: existing,
        ),
      ),
    );
  }

  Future<void> _openDocumentForm({TravelDocument? existing}) async {
    final controller = AppScope.of(context);
    if (controller.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a pet first before adding documents.'),
        ),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => _DocumentFormScreen(
          pets: controller.pets,
          initialDocument: existing,
        ),
      ),
    );
  }

  Future<void> _confirmDelete({
    required String title,
    required Future<void> Function() onDelete,
  }) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete "$title"?'),
        content: const Text('This removes the entry from local storage.'),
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
    if (ok == true) {
      await onDelete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final records = controller.healthRecords
        .where(
          (r) => _matchesFilter(
            r.title,
            r.category,
            controller.petNameById(r.petId),
            r.statusAt(),
          ),
        )
        .toList();
    final docs = controller.documents
        .where(
          (d) => _matchesFilter(
            d.title,
            d.category,
            controller.petNameById(d.petId),
            d.statusAt(),
          ),
        )
        .toList();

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
        onPressed: () =>
            _tabController.index == 0 ? _openHealthForm() : _openDocumentForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add entry'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xs,
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSpacing.maxContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search),
                      hintText: 'Search by title, category, or pet',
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
                      for (final label in const [
                        'All',
                        'Valid',
                        'Due soon',
                        'Expired',
                        'No expiry',
                      ])
                        FilterChip(
                          label: Text(label),
                          selected: _statusFilter == label,
                          onSelected: (_) =>
                              setState(() => _statusFilter = label),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildList(
                  isEmptySource: controller.healthRecords.isEmpty,
                  itemCount: records.length,
                  emptyIcon: Icons.medical_services_outlined,
                  emptyTitle: 'No health records yet',
                  emptyMessage: 'Add vaccinations, checkups, and medications to track expiry dates offline.',
                  onAdd: _openHealthForm,
                  itemBuilder: (i) {
                    final r = records[i];
                    final status = r.statusAt();
                    return _EntryCard(
                      title: r.title,
                      subtitle:
                          '${controller.petNameById(r.petId)} • ${r.category}',
                      dateText:
                          'Date: ${ModelDates.formatDisplay(r.recordDate)}',
                      expiryText:
                          'Expiry: ${ModelDates.formatDisplay(r.expiryDate, fallback: 'None')}',
                      badgeLabel: _labelFor(status),
                      badgeTone: _toneFor(status),
                      onEdit: () => _openHealthForm(existing: r),
                      onDelete: () => _confirmDelete(
                        title: r.title,
                        onDelete: () => controller.deleteHealthRecord(r.id),
                      ),
                    );
                  },
                ),
                _buildList(
                  isEmptySource: controller.documents.isEmpty,
                  itemCount: docs.length,
                  emptyIcon: Icons.folder_open_outlined,
                  emptyTitle: 'No travel documents yet',
                  emptyMessage: 'Track certificates, permits, and attachment references locally (never uploaded).',
                  onAdd: _openDocumentForm,
                  itemBuilder: (i) {
                    final d = docs[i];
                    final status = d.statusAt();
                    return _EntryCard(
                      title: d.title,
                      subtitle:
                          '${controller.petNameById(d.petId)} • ${d.category}${d.attachmentName != null ? ' • ${d.attachmentName}' : ''}',
                      dateText:
                          'Issued: ${ModelDates.formatDisplay(d.issuedDate)}',
                      expiryText:
                          'Expiry: ${ModelDates.formatDisplay(d.expiryDate, fallback: 'None')}',
                      badgeLabel: _labelFor(status),
                      badgeTone: _toneFor(status),
                      onEdit: () => _openDocumentForm(existing: d),
                      onDelete: () => _confirmDelete(
                        title: d.title,
                        onDelete: () => controller.deleteDocument(d.id),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList({
    required bool isEmptySource,
    required int itemCount,
    required IconData emptyIcon,
    required String emptyTitle,
    required String emptyMessage,
    required VoidCallback onAdd,
    required Widget Function(int index) itemBuilder,
  }) {
    if (isEmptySource) {
      return EmptyStateView(
        icon: emptyIcon,
        title: emptyTitle,
        message: emptyMessage,
        actionLabel: 'Add entry',
        onAction: onAdd,
      );
    }
    if (itemCount == 0) {
      return EmptyStateView(
        icon: Icons.search_off_rounded,
        title: 'No matching entries',
        message: 'Clear your search or status filter to view all entries.',
        actionLabel: 'Clear filters',
        onAction: () => setState(() {
          _searchCtrl.clear();
          _statusFilter = 'All';
        }),
      );
    }
    return SingleChildScrollView(
      child: AppPageContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < itemCount; i++) ...[
              itemBuilder(i),
              const SizedBox(height: AppSpacing.md),
            ],
          ],
        ),
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.title,
    required this.subtitle,
    required this.dateText,
    required this.expiryText,
    required this.badgeLabel,
    required this.badgeTone,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final String dateText;
  final String expiryText;
  final String badgeLabel;
  final StatusTone badgeTone;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleSmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                StatusBadge(label: badgeLabel, tone: badgeTone),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.xs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(dateText, style: theme.textTheme.bodySmall),
                Text(expiryText, style: theme.textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HealthRecordFormScreen extends StatefulWidget {
  const _HealthRecordFormScreen({required this.pets, this.initialRecord});

  final List<Pet> pets;
  final HealthRecord? initialRecord;

  @override
  State<_HealthRecordFormScreen> createState() =>
      _HealthRecordFormScreenState();
}

class _HealthRecordFormScreenState extends State<_HealthRecordFormScreen> {
  static const _categories = [
    'Vaccination',
    'Vet Checkup',
    'Medication',
    'Deworming',
    'Allergy',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _clinicCtrl;
  late final TextEditingController _notesCtrl;
  late String _petId;
  late String _category;
  DateTime? _recordDate;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    final r = widget.initialRecord;
    _titleCtrl = TextEditingController(text: r?.title ?? '');
    _clinicCtrl = TextEditingController(text: r?.clinicName ?? '');
    _notesCtrl = TextEditingController(text: r?.notes ?? '');
    _petId = r?.petId ?? widget.pets.first.id;
    _category = r?.category ?? _categories.first;
    _recordDate = r?.recordDate ?? DateTime.now();
    _expiryDate = r?.expiryDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _clinicCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isExpiry) async {
    final initial = isExpiry
        ? (_expiryDate ?? _recordDate ?? DateTime.now())
        : (_recordDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _recordDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_recordDate != null &&
        _expiryDate != null &&
        _expiryDate!.isBefore(_recordDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expiry date cannot be before the record date.'),
        ),
      );
      return;
    }
    final now = DateTime.now();
    final record = HealthRecord(
      id: widget.initialRecord?.id ?? 'hr-${now.microsecondsSinceEpoch}',
      petId: _petId,
      title: _titleCtrl.text.trim(),
      category: _category,
      recordDate: _recordDate,
      expiryDate: _expiryDate,
      clinicName: _clinicCtrl.text.trim().isEmpty
          ? null
          : _clinicCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: widget.initialRecord?.createdAt ?? now,
      updatedAt: now,
    );
    await AppScope.of(context).saveHealthRecord(record);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialRecord == null
              ? 'Add health record'
              : 'Edit health record',
        ),
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _petId,
                  decoration: const InputDecoration(labelText: 'Pet *'),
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
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(labelText: 'Title *'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a title.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        'Date: ${ModelDates.formatDisplay(_recordDate)}',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.event_available_outlined),
                      label: Text(
                        'Expiry: ${ModelDates.formatDisplay(_expiryDate, fallback: 'None')}',
                      ),
                    ),
                    if (_expiryDate != null)
                      TextButton(
                        onPressed: () => setState(() => _expiryDate = null),
                        child: const Text('Clear expiry'),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _clinicCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Clinic / Veterinarian',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save record'),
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

class _DocumentFormScreen extends StatefulWidget {
  const _DocumentFormScreen({required this.pets, this.initialDocument});

  final List<Pet> pets;
  final TravelDocument? initialDocument;

  @override
  State<_DocumentFormScreen> createState() => _DocumentFormScreenState();
}

class _DocumentFormScreenState extends State<_DocumentFormScreen> {
  static const _categories = [
    'Certificate',
    'Identity',
    'Travel Permit',
    'Insurance',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _attachmentNameCtrl;
  late final TextEditingController _notesCtrl;
  late String _petId;
  late String _category;
  DateTime? _issuedDate;
  DateTime? _expiryDate;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDocument;
    _titleCtrl = TextEditingController(text: d?.title ?? '');
    _attachmentNameCtrl = TextEditingController(text: d?.attachmentName ?? '');
    _notesCtrl = TextEditingController(text: d?.notes ?? '');
    _petId = d?.petId ?? widget.pets.first.id;
    _category = d?.category ?? _categories.first;
    _issuedDate = d?.issuedDate;
    _expiryDate = d?.expiryDate;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _attachmentNameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(bool isExpiry) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: (isExpiry ? _expiryDate : _issuedDate) ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2040),
    );
    if (picked != null && mounted) {
      setState(() {
        if (isExpiry) {
          _expiryDate = picked;
        } else {
          _issuedDate = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_issuedDate != null &&
        _expiryDate != null &&
        _expiryDate!.isBefore(_issuedDate!)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Expiry date cannot be before the issued date.'),
        ),
      );
      return;
    }
    final now = DateTime.now();
    final doc = TravelDocument(
      id: widget.initialDocument?.id ?? 'doc-${now.microsecondsSinceEpoch}',
      petId: _petId,
      title: _titleCtrl.text.trim(),
      category: _category,
      issuedDate: _issuedDate,
      expiryDate: _expiryDate,
      attachmentName: _attachmentNameCtrl.text.trim().isEmpty
          ? null
          : _attachmentNameCtrl.text.trim(),
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
      createdAt: widget.initialDocument?.createdAt ?? now,
      updatedAt: now,
    );
    await AppScope.of(context).saveDocument(doc);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialDocument == null ? 'Add document' : 'Edit document',
        ),
      ),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _petId,
                  decoration: const InputDecoration(labelText: 'Pet *'),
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
                TextFormField(
                  controller: _titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Document title *',
                  ),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Enter a title.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: _categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _category = v);
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _pickDate(false),
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        'Issued: ${ModelDates.formatDisplay(_issuedDate, fallback: 'None')}',
                      ),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickDate(true),
                      icon: const Icon(Icons.event_available_outlined),
                      label: Text(
                        'Expiry: ${ModelDates.formatDisplay(_expiryDate, fallback: 'None')}',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _attachmentNameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Local attachment label / filename',
                    helperText: 'Metadata only — files are never uploaded. Keep originals on your device.',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Notes'),
                ),
                const SizedBox(height: AppSpacing.xl),
                Align(
                  alignment: Alignment.centerRight,
                  child: FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Save document'),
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

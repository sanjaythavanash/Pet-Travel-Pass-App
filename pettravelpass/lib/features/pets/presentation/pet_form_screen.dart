import 'package:material_ui/material_ui.dart';

import '../../../core/state/app_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/pet.dart';
import '../../../shared/widgets/app_page_container.dart';

/// Reusable form screen for adding or editing a persisted [Pet].
class PetFormScreen extends StatefulWidget {
  const PetFormScreen({super.key, this.initialPet, this.onSaved});

  final Pet? initialPet;
  final ValueChanged<Pet>? onSaved;

  bool get isEditing => initialPet != null;

  @override
  State<PetFormScreen> createState() => _PetFormScreenState();
}

class _PetFormScreenState extends State<PetFormScreen> {
  static const List<String> _speciesOptions = [
    'Dog',
    'Cat',
    'Bird',
    'Rabbit',
    'Other',
  ];

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _breedController;
  late final TextEditingController _weightController;
  late final TextEditingController _microchipController;
  late final TextEditingController _ownerNameController;
  late final TextEditingController _ownerPhoneController;
  late final TextEditingController _photoRefController;
  late final TextEditingController _notesController;

  late String _species;
  DateTime? _dateOfBirth;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final pet = widget.initialPet;
    _nameController = TextEditingController(text: pet?.name ?? '');
    _breedController = TextEditingController(text: pet?.breed ?? '');
    _weightController = TextEditingController(
      text: pet?.weightKg?.toString() ?? '',
    );
    _microchipController = TextEditingController(text: pet?.microchipId ?? '');
    _ownerNameController = TextEditingController(text: pet?.ownerName ?? '');
    _ownerPhoneController = TextEditingController(text: pet?.ownerPhone ?? '');
    _photoRefController = TextEditingController(text: pet?.photoRef ?? '');
    _notesController = TextEditingController(text: pet?.notes ?? '');
    _species = pet != null && _speciesOptions.contains(pet.species)
        ? pet.species
        : _speciesOptions.first;
    _dateOfBirth = pet?.dateOfBirth;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _breedController.dispose();
    _weightController.dispose();
    _microchipController.dispose();
    _ownerNameController.dispose();
    _ownerPhoneController.dispose();
    _photoRefController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDateOfBirth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _dateOfBirth ?? DateTime(now.year - 2, now.month, now.day),
      firstDate: DateTime(1990),
      lastDate: now,
    );
    if (picked != null && mounted) {
      setState(() => _dateOfBirth = picked);
    }
  }

  String? _optionalText(TextEditingController controller) {
    final trimmed = controller.text.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);

    final now = DateTime.now();
    final weightText = _weightController.text.trim();
    final parsedWeight = weightText.isEmpty ? null : double.parse(weightText);

    final pet = Pet(
      id: widget.initialPet?.id ?? 'pet-${now.microsecondsSinceEpoch}',
      name: _nameController.text.trim(),
      species: _species,
      breed: _optionalText(_breedController),
      dateOfBirth: _dateOfBirth,
      weightKg: parsedWeight,
      microchipId: _optionalText(_microchipController),
      ownerName: _optionalText(_ownerNameController),
      ownerPhone: _optionalText(_ownerPhoneController),
      photoRef: _optionalText(_photoRefController),
      notes: _optionalText(_notesController),
      createdAt: widget.initialPet?.createdAt ?? now,
      updatedAt: now,
    );

    try {
      final controller = AppScope.maybeOf(context);
      if (controller != null) {
        await controller.savePet(pet);
      }
      widget.onSaved?.call(pet);
      if (mounted) {
        Navigator.of(context).maybePop(pet);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not save pet: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(widget.isEditing ? 'Edit pet' : 'Add pet')),
      body: SingleChildScrollView(
        child: AppPageContainer(
          maxWidth: AppSpacing.maxFormWidth,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Fields marked with * are required. Data is saved locally on this device or browser.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Identity', style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Pet name *',
                            hintText: 'e.g. Buddy',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return "Please enter your pet's name.";
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        DropdownButtonFormField<String>(
                          initialValue: _species,
                          decoration: const InputDecoration(
                            labelText: 'Species *',
                          ),
                          items: [
                            for (final item in _speciesOptions)
                              DropdownMenuItem(value: item, child: Text(item)),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _species = value);
                            }
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _breedController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Breed',
                            hintText: 'e.g. Golden Retriever',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        InkWell(
                          onTap: _pickDateOfBirth,
                          borderRadius: AppRadii.control,
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Date of birth',
                              suffixIcon: _dateOfBirth == null
                                  ? const Icon(Icons.calendar_today_outlined)
                                  : IconButton(
                                      tooltip: 'Clear date',
                                      icon: const Icon(Icons.clear),
                                      onPressed: () =>
                                          setState(() => _dateOfBirth = null),
                                    ),
                            ),
                            child: Text(
                              ModelDates.formatDisplay(
                                _dateOfBirth,
                                fallback: 'Tap to select',
                              ),
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: _dateOfBirth == null
                                    ? scheme.onSurfaceVariant
                                    : scheme.onSurface,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _weightController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Weight (kg)',
                            hintText: 'e.g. 12.5',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return null;
                            }
                            final parsed = double.tryParse(value.trim());
                            if (parsed == null || parsed <= 0 || parsed > 200) {
                              return 'Enter a valid weight between 0 and 200 kg.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _microchipController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Microchip ID',
                            hintText: 'Optional 15-digit ISO microchip',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _photoRefController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Photo label / local reference',
                            hintText:
                                'Optional note (Web stores metadata only)',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Owner & notes',
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _ownerNameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Owner name',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _ownerPhoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'Emergency contact number',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        TextFormField(
                          controller: _notesController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Travel notes',
                            hintText:
                                'Comfort items, allergies, or feeding tips',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.sm,
                  alignment: WrapAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: _saving
                          ? null
                          : () => Navigator.of(context).maybePop(),
                      child: const Text('Cancel'),
                    ),
                    FilledButton.icon(
                      onPressed: _saving ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        widget.isEditing ? 'Save changes' : 'Add pet',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

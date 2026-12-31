/// Temporary in-memory sample data for Phase 2 UI review.
/// Replaced by real domain models and SQLite persistence in Phase 3.
class SamplePet {
  const SamplePet({
    required this.id,
    required this.name,
    required this.species,
    this.breed,
    this.dateOfBirth,
    this.weightKg,
    this.microchipId,
    this.ownerName,
    this.ownerPhone,
    this.notes,
    this.vaccinesCurrent = true,
  });

  final String id;
  final String name;
  final String species;
  final String? breed;
  final DateTime? dateOfBirth;
  final double? weightKg;
  final String? microchipId;
  final String? ownerName;
  final String? ownerPhone;
  final String? notes;
  final bool vaccinesCurrent;

  String get ageSummary {
    if (dateOfBirth == null) return 'Age not added';
    final now = DateTime.now();
    var years = now.year - dateOfBirth!.year;
    final hadBirthday =
        now.month > dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day >= dateOfBirth!.day);
    if (!hadBirthday) years -= 1;
    if (years <= 0) {
      final months =
          ((now.year - dateOfBirth!.year) * 12) +
          (now.month - dateOfBirth!.month);
      return months <= 1 ? 'Under 1 month' : '$months months';
    }
    return years == 1 ? '1 year' : '$years years';
  }
}

final List<SamplePet> kSamplePets = [
  SamplePet(
    id: 'sample-pet-1',
    name: 'Buddy',
    species: 'Dog',
    breed: 'Golden Retriever',
    dateOfBirth: DateTime(2023, 5, 12),
    weightKg: 29.5,
    microchipId: '985112000123456',
    ownerName: 'Aarav Sharma',
    ownerPhone: '+91 98765 43210',
    notes: 'Friendly in cars. Prefers soft travel blanket and water breaks.',
    vaccinesCurrent: true,
  ),
  SamplePet(
    id: 'sample-pet-2',
    name: 'Luna',
    species: 'Cat',
    breed: 'British Shorthair',
    dateOfBirth: DateTime(2024, 3, 20),
    weightKg: 4.1,
    ownerName: 'Aarav Sharma',
    notes: 'Use ventilated hard carrier during transit.',
    vaccinesCurrent: false,
  ),
  const SamplePet(
    id: 'sample-pet-3',
    name: 'Milo',
    species: 'Dog',
    vaccinesCurrent: true,
  ),
];

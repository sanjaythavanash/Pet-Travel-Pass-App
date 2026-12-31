import '../../../shared/widgets/status_badge.dart';

class SampleHealthEntry {
  const SampleHealthEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.petName,
    this.dateLabel,
    this.expiryLabel,
    required this.statusLabel,
    required this.statusTone,
    this.notes,
  });

  final String id;
  final String title;
  final String category;
  final String petName;
  final String? dateLabel;
  final String? expiryLabel;
  final String statusLabel;
  final StatusTone statusTone;
  final String? notes;
}

const List<SampleHealthEntry> kSampleHealthRecords = [
  SampleHealthEntry(
    id: 'hr-1',
    title: 'Rabies Booster Vaccination (Annual Domestic & Interstate)',
    category: 'Vaccination',
    petName: 'Buddy',
    dateLabel: '2026-08-14',
    expiryLabel: '2027-08-14',
    statusLabel: 'Valid',
    statusTone: StatusTone.success,
    notes: 'Administered at Green Paws Clinic.',
  ),
  SampleHealthEntry(
    id: 'hr-2',
    title: 'FVRCP Core Checkup',
    category: 'Vet Checkup',
    petName: 'Luna',
    dateLabel: '2025-12-02',
    expiryLabel: '2027-01-10',
    statusLabel: 'Due soon',
    statusTone: StatusTone.warning,
    notes: 'Schedule follow-up before upcoming trip.',
  ),
  SampleHealthEntry(
    id: 'hr-3',
    title: 'Deworming Treatment',
    category: 'Medication',
    petName: 'Milo',
    dateLabel: '2026-10-05',
    statusLabel: 'Recorded',
    statusTone: StatusTone.info,
  ),
];

const List<SampleHealthEntry> kSampleDocuments = [
  SampleHealthEntry(
    id: 'doc-1',
    title: 'Rabies Vaccination Certificate (Signed Clinic Copy)',
    category: 'Certificate',
    petName: 'Buddy',
    dateLabel: '2026-08-14',
    expiryLabel: '2027-08-14',
    statusLabel: 'Valid',
    statusTone: StatusTone.success,
    notes: 'Local attachment metadata stored offline only.',
  ),
  SampleHealthEntry(
    id: 'doc-2',
    title: 'Microchip Registration Summary',
    category: 'Identity',
    petName: 'Buddy',
    statusLabel: 'No expiry',
    statusTone: StatusTone.neutral,
  ),
  SampleHealthEntry(
    id: 'doc-3',
    title: 'Fit-to-Travel Veterinary Letter',
    category: 'Travel Permit',
    petName: 'Luna',
    dateLabel: '2026-01-01',
    expiryLabel: '2026-02-01',
    statusLabel: 'Expired',
    statusTone: StatusTone.danger,
  ),
];

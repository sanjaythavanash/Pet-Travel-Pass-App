class SampleChecklistItem {
  const SampleChecklistItem({
    required this.id,
    required this.label,
    this.isDone = false,
  });

  final String id;
  final String label;
  final bool isDone;

  SampleChecklistItem copyWith({bool? isDone}) {
    return SampleChecklistItem(
      id: id,
      label: label,
      isDone: isDone ?? this.isDone,
    );
  }
}

class SampleTrip {
  const SampleTrip({
    required this.id,
    required this.title,
    required this.destination,
    required this.travelMode,
    required this.petName,
    required this.startDate,
    required this.endDate,
    this.notes,
    required this.checklist,
  });

  final String id;
  final String title;
  final String destination;
  final String travelMode;
  final String petName;
  final String startDate;
  final String endDate;
  final String? notes;
  final List<SampleChecklistItem> checklist;

  int get completedCount => checklist.where((i) => i.isDone).length;

  double get progress =>
      checklist.isEmpty ? 0 : completedCount / checklist.length;
}

const List<SampleTrip> kSampleTrips = [
  SampleTrip(
    id: 'trip-1',
    title: 'Coastal Weekend',
    destination: 'Goa',
    travelMode: 'Car',
    petName: 'Buddy',
    startDate: '2027-01-18',
    endDate: '2027-01-21',
    notes: 'Plan shaded water breaks every 2 hours.',
    checklist: [
      SampleChecklistItem(
        id: 'c1',
        label: 'Pack rabies certificate copy',
        isDone: true,
      ),
      SampleChecklistItem(
        id: 'c2',
        label: 'Verify microchip tag',
        isDone: true,
      ),
      SampleChecklistItem(
        id: 'c3',
        label: 'Pack travel bowl & food',
        isDone: true,
      ),
      SampleChecklistItem(id: 'c4', label: 'Confirm pet-friendly stay'),
    ],
  ),
  SampleTrip(
    id: 'trip-2',
    title: 'Vet Specialist Visit',
    destination: 'Bengaluru',
    travelMode: 'Train',
    petName: 'Luna',
    startDate: '2027-02-05',
    endDate: '2027-02-06',
    checklist: [
      SampleChecklistItem(
        id: 'c5',
        label: 'Inspect ventilated carrier',
        isDone: true,
      ),
      SampleChecklistItem(id: 'c6', label: 'Get fit-to-travel letter'),
    ],
  ),
];

class AvailabilityWindow {
  final String id;
  final String tutorId;
  final DateTime startUTC;
  final DateTime endUTC;
  final int capacity;
  final String status; // 'open' | 'closed'

  AvailabilityWindow({
    required this.id,
    required this.tutorId,
    required this.startUTC,
    required this.endUTC,
    required this.capacity,
    required this.status,
  });

  factory AvailabilityWindow.fromMap(String id, String tutorId, Map<String, dynamic> map) {
    return AvailabilityWindow(
      id: id,
      tutorId: tutorId,
      startUTC: (map['startUTC'] as DateTime?) ?? DateTime.parse(map['startUTC'].toString()),
      endUTC: (map['endUTC'] as DateTime?) ?? DateTime.parse(map['endUTC'].toString()),
      capacity: map['capacity'] ?? 1,
      status: map['status'] ?? 'open',
    );
  }

  Map<String, dynamic> toMap() => {
        'startUTC': startUTC.toUtc(),
        'endUTC': endUTC.toUtc(),
        'capacity': capacity,
        'status': status,
      };
}

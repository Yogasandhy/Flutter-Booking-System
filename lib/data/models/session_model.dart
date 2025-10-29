class SessionModel {
  final String id;
  final String tutorId;
  final DateTime startUTC;
  final DateTime endUTC;
  final String status; // 'scheduled' | 'cancelled' | 'completed'
  final int capacity;
  final String? parentId;
  final String? studentName;

  SessionModel({
    required this.id,
    required this.tutorId,
    required this.startUTC,
    required this.endUTC,
    required this.status,
    required this.capacity,
    this.parentId,
    this.studentName,
  });

  factory SessionModel.fromMap(String id, Map<String, dynamic> map) {
    return SessionModel(
      id: id,
      tutorId: map['tutorId'] ?? '',
      startUTC: (map['startUTC'] as DateTime?) ?? DateTime.parse(map['startUTC'].toString()),
      endUTC: (map['endUTC'] as DateTime?) ?? DateTime.parse(map['endUTC'].toString()),
      status: map['status'] ?? 'scheduled',
      capacity: map['capacity'] ?? 1,
      parentId: map['parentId'],
      studentName: map['studentName'],
    );
  }

  Map<String, dynamic> toMap() => {
        'tutorId': tutorId,
        'startUTC': startUTC.toUtc(),
        'endUTC': endUTC.toUtc(),
        'status': status,
        'capacity': capacity,
        if (parentId != null) 'parentId': parentId,
        if (studentName != null) 'studentName': studentName,
      };
}

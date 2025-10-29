class BookingModel {
  final String id;
  final String sessionId;
  final String tutorId;
  final String? tutorName;
  final String parentId;
  final String studentName;
  final DateTime startUTC;
  final DateTime endUTC;
  final String status; // 'confirmed' | 'cancelled' | 'attended' | 'noShow'
  final DateTime createdAt;
  final String? clientRequestId;
  final String? availabilityWindowId;

  BookingModel({
    required this.id,
    required this.sessionId,
    required this.tutorId,
    this.tutorName,
    required this.parentId,
    required this.studentName,
    required this.startUTC,
    required this.endUTC,
    required this.status,
    required this.createdAt,
    this.clientRequestId,
    this.availabilityWindowId,
  });

  factory BookingModel.fromMap(String id, Map<String, dynamic> map) {
    return BookingModel(
      id: id,
      sessionId: map['sessionId'] ?? '',
      tutorId: map['tutorId'] ?? '',
      tutorName: map['tutorName'],
      parentId: map['parentId'] ?? '',
      studentName: map['studentName'] ?? '',
      startUTC: (map['startUTC'] as DateTime?) ?? DateTime.parse(map['startUTC'].toString()),
      endUTC: (map['endUTC'] as DateTime?) ?? DateTime.parse(map['endUTC'].toString()),
      status: map['status'] ?? 'confirmed',
      createdAt: (map['createdAt'] as DateTime?) ?? DateTime.parse(map['createdAt'].toString()),
      clientRequestId: map['clientRequestId'],
      availabilityWindowId: map['availabilityWindowId'],
    );
  }

  Map<String, dynamic> toMap() => {
        'sessionId': sessionId,
        'tutorId': tutorId,
        if (tutorName != null) 'tutorName': tutorName,
        'parentId': parentId,
        'studentName': studentName,
        'startUTC': startUTC.toUtc(),
        'endUTC': endUTC.toUtc(),
        'status': status,
        'createdAt': createdAt.toUtc(),
        if (clientRequestId != null) 'clientRequestId': clientRequestId,
        if (availabilityWindowId != null) 'availabilityWindowId': availabilityWindowId,
      };
}

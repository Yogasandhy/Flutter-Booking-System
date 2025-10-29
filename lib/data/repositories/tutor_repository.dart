import 'package:cloud_firestore/cloud_firestore.dart';

import '../datasources/firestore_service.dart';
import '../models/availability_model.dart';
import '../models/session_model.dart';
import '../models/tutor_model.dart';

class TutorRepository {
  final FirestoreService _fs;
  TutorRepository(this._fs);

  // Tutors list
  Stream<List<TutorModel>> streamTutors({String? search}) {
    final col = _fs.col('tutors');
    Query<Map<String, dynamic>> q = col;
    if (search != null && search.trim().isNotEmpty) {
      // Simple naive search by name/subject (requires composite index for real apps)
      q = q.where('name', isGreaterThanOrEqualTo: search).where('name', isLessThan: '${search}z');
    }
    return q.snapshots().map((s) => s.docs
        .map((d) => TutorModel.fromMap(d.id, d.data()))
        .toList());
  }

  // Availability windows for a tutor (subcollection)
  Stream<List<AvailabilityWindow>> streamAvailability(String tutorId, {bool onlyOpen = true}) {
    // Avoid server-side orderBy + where combos to prevent composite index requirements.
    Query<Map<String, dynamic>> q = _fs.col('tutors/$tutorId/availability');
    if (onlyOpen) q = q.where('status', isEqualTo: 'open');
    return q.snapshots().map((s) {
      final list = s.docs.map((d) {
        final data = d.data();
        final startTs = data['startUTC'] as Timestamp?;
        final endTs = data['endUTC'] as Timestamp?;
        return AvailabilityWindow(
          id: d.id,
          tutorId: tutorId,
          startUTC: (startTs ?? Timestamp.now()).toDate().toUtc(),
          endUTC: (endTs ?? Timestamp.now()).toDate().toUtc(),
          capacity: data['capacity'] ?? 1,
          status: data['status'] ?? 'open',
        );
      }).toList();

      // Client-side filters and sorting
      final now = DateTime.now().toUtc();
      final filtered = list
          .where((w) => w.startUTC.isAfter(now))
          .toList()
        ..sort((a, b) => a.startUTC.compareTo(b.startUTC));
      return filtered;
    });
  }

  // Fetch single tutor profile
  Future<TutorModel?> getTutor(String tutorId) async {
    final doc = await _fs.doc('tutors/$tutorId').get();
    if (!doc.exists) return null;
    return TutorModel.fromMap(doc.id, doc.data()!);
  }

  Future<void> publishAvailability({
    required String tutorId,
    required DateTime startUTC,
    required DateTime endUTC,
    int capacity = 1,
  }) async {
    await _fs.add('tutors/$tutorId/availability', {
      'startUTC': Timestamp.fromDate(startUTC.toUtc()),
      'endUTC': Timestamp.fromDate(endUTC.toUtc()),
      'capacity': capacity,
      'status': 'open',
    });
  }

  Future<void> closeAvailability({required String tutorId, required String windowId}) async {
    await _fs.update('tutors/$tutorId/availability/$windowId', {'status': 'closed'});
  }

  Future<void> reopenAvailability({required String tutorId, required String windowId}) async {
    await _fs.update('tutors/$tutorId/availability/$windowId', {'status': 'open'});
  }

  Future<void> deleteAvailability({required String tutorId, required String windowId}) async {
    await _fs.doc('tutors/$tutorId/availability/$windowId').delete();
  }

  Future<void> updateAvailability({
    required String tutorId,
    required String windowId,
    DateTime? startUTC,
    DateTime? endUTC,
    int? capacity,
    String? status,
  }) async {
    final data = <String, dynamic>{};
    if (startUTC != null) data['startUTC'] = Timestamp.fromDate(startUTC.toUtc());
    if (endUTC != null) data['endUTC'] = Timestamp.fromDate(endUTC.toUtc());
    if (capacity != null) data['capacity'] = capacity;
    if (status != null) data['status'] = status;
    await _fs.update('tutors/$tutorId/availability/$windowId', data);
  }

  // Tutor sessions
  Stream<List<SessionModel>> streamTutorSessions(String tutorId) {
    return _fs
        .col('sessions')
        .where('tutorId', isEqualTo: tutorId)
        .orderBy('startUTC')
        .snapshots()
        .map((s) => s.docs.map((d) {
              final data = d.data();
              final startTs = data['startUTC'] as Timestamp?;
              final endTs = data['endUTC'] as Timestamp?;
              return SessionModel(
                id: d.id,
                tutorId: data['tutorId'] ?? tutorId,
                startUTC: (startTs ?? Timestamp.now()).toDate().toUtc(),
                endUTC: (endTs ?? Timestamp.now()).toDate().toUtc(),
                status: data['status'] ?? 'scheduled',
                capacity: data['capacity'] ?? 1,
                parentId: data['parentId'],
                studentName: data['studentName'],
              );
            }).toList());
  }

  Future<void> cancelSession(String sessionId) async {
    await _fs.update('sessions/$sessionId', {'status': 'cancelled'});
  }
}

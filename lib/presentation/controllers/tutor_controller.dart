import 'dart:async';
import 'package:get/get.dart';

import '../../data/models/availability_model.dart';
import '../../data/models/session_model.dart';
import '../../data/models/tutor_model.dart';
import '../../data/repositories/tutor_repository.dart';
import '../../data/repositories/booking_repository.dart';

class TutorController extends GetxController {
  final TutorRepository _repo;
  final BookingRepository _bookingRepo;
  TutorController(this._repo, this._bookingRepo);

  RxList<TutorModel> tutors = <TutorModel>[].obs;
  RxList<AvailabilityWindow> myAvailability = <AvailabilityWindow>[].obs;
  RxList<SessionModel> mySessions = <SessionModel>[].obs;

  RxString search = ''.obs;
  RxBool loading = false.obs;
  RxString error = ''.obs;
  
  // Internals to avoid duplicate listeners and apply debounce
  StreamSubscription<List<TutorModel>>? _tutorsSub;
  Worker? _searchWorker;

  @override
  void onInit() {
    super.onInit();
    // Initial subscribe
    _subscribeTutors();
    // Debounced search
    _searchWorker = debounce<String>(search, (_) => _subscribeTutors(), time: const Duration(milliseconds: 350));
  }

  void bindTutors() {
    // Backward-compat for existing callers
    _subscribeTutors();
  }

  void _subscribeTutors() {
    _tutorsSub?.cancel();
    _tutorsSub = _repo.streamTutors(search: search.value).listen((list) {
      // Optional client-side filter by subject for broader matching
      final q = search.value.trim().toLowerCase();
      if (q.isNotEmpty) {
        tutors.assignAll(list.where((t) =>
            t.name.toLowerCase().contains(q) ||
            (t.subject).toLowerCase().contains(q)).toList());
      } else {
        tutors.assignAll(list);
      }
    });
  }

  void bindMyAvailability(String tutorId, {bool onlyOpen = true, bool? onlyFuture}) {
    // onlyFuture kept for backward-compat with callers; filtering is handled in repo client-side
    _repo.streamAvailability(tutorId, onlyOpen: onlyOpen).listen((list) => myAvailability.assignAll(list));
  }

  void bindMySessions(String tutorId) {
    _repo.streamTutorSessions(tutorId).listen((list) => mySessions.assignAll(list));
  }

  Future<void> publishAvailability({
    required String tutorId,
    required DateTime startUTC,
    required DateTime endUTC,
  }) async {
    try {
      loading.value = true;
      await _repo.publishAvailability(tutorId: tutorId, startUTC: startUTC, endUTC: endUTC);
    } catch (e) {
      error.value = e.toString();
    } finally {
      loading.value = false;
    }
  }

  Future<void> closeAvailability({required String tutorId, required String windowId}) async {
    await _repo.closeAvailability(tutorId: tutorId, windowId: windowId);
  }

  Future<void> reopenAvailability({required String tutorId, required String windowId}) async {
    await _repo.reopenAvailability(tutorId: tutorId, windowId: windowId);
  }

  Future<void> deleteAvailability({required String tutorId, required String windowId}) async {
    await _repo.deleteAvailability(tutorId: tutorId, windowId: windowId);
  }

  Future<void> updateAvailability({
    required String tutorId,
    required String windowId,
    DateTime? startUTC,
    DateTime? endUTC,
    int? capacity,
    String? status,
  }) async {
    await _repo.updateAvailability(
      tutorId: tutorId,
      windowId: windowId,
      startUTC: startUTC,
      endUTC: endUTC,
      capacity: capacity,
      status: status,
    );
  }

  Future<void> cancelSession(String sessionId) async {
    await _repo.cancelSession(sessionId);
  }

  // Cancel a session and related bookings; optionally reopen availability handled in booking repo
  Future<void> cancelSessionAndBookings(String sessionId) async {
    await _repo.cancelSession(sessionId);
    await _bookingRepo.cancelBookingsBySession(sessionId);
  }

  // Complete a session and mark related bookings as attended
  Future<void> completeSessionAndBookings(String sessionId) async {
    await _bookingRepo.completeSession(sessionId);
    await _bookingRepo.markBookingsAttendedBySession(sessionId);
  }

  @override
  void onClose() {
    _tutorsSub?.cancel();
    _searchWorker?.dispose();
    super.onClose();
  }
}

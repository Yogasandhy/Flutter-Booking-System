import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/app_routes.dart';
import '../../data/models/user_model.dart';

class AuthController extends GetxController {
  final fb.FirebaseAuth _auth = fb.FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Rxn<fb.User> firebaseUser = Rxn<fb.User>();
  Rxn<UserModel> profile = Rxn<UserModel>();
  RxBool loading = false.obs;
  RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    firebaseUser.bindStream(_auth.authStateChanges());
    ever<fb.User?>(firebaseUser, (user) async {
      if (user == null) {
        profile.value = null;
        if (Get.currentRoute != AppRoutes.login) {
          Get.offAllNamed(AppRoutes.login);
        }
      } else {
        // Load profile (handle rules errors gracefully)
        try {
          final doc = await _db.collection('users').doc(user.uid).get();
          if (doc.exists) {
            profile.value = UserModel.fromMap(doc.id, doc.data()!);
            // Sync role/profile if a tutors/{uid} doc exists
            await _ensureTutorConsistency(user);
            // Ensure we navigate away from /login when already authenticated
            _routeByRole();
          } else {
            profile.value = null; // user must complete register
            if (Get.currentRoute != AppRoutes.register) {
              Get.offAllNamed(AppRoutes.register, parameters: {
                'email': user.email ?? '',
                'name': user.displayName ?? '',
              });
            }
          }
        } on FirebaseException catch (e) {
          error.value = e.message ?? 'Gagal membaca profil. Periksa Firestore Rules.';
          profile.value = null;
        }
      }
    });
  }

  Future<void> ensureProfile({required String role, required String timezone, String? name}) async {
    final user = _auth.currentUser;
    if (user == null) return;
    final doc = _db.collection('users').doc(user.uid);
    await doc.set({
      'role': role,
      'name': name ?? (user.displayName ?? ''),
      'email': user.email ?? '',
      'timezone': timezone,
    }, SetOptions(merge: true));
    final snapshot = await doc.get();
    profile.value = UserModel.fromMap(snapshot.id, snapshot.data()!);

    // If tutor, ensure a tutors/{tutorId} doc exists for discovery
    if (role == 'tutor') {
      final tDoc = _db.collection('tutors').doc(user.uid);
      final exists = await tDoc.get();
      if (!exists.exists) {
        await tDoc.set({
          'userId': user.uid,
          'name': name ?? (user.displayName ?? user.email ?? 'Tutor'),
          'subject': 'General',
          'timezone': timezone,
        });
      }
    }
  }

  Future<bool> signInWithEmail(String email, String password) async {
    try {
      loading.value = true;
      error.value = '';
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      // After sign-in, if profile exists route, else go to register to complete profile
      final user = _auth.currentUser;
      if (user != null) {
        try {
          final doc = await _db.collection('users').doc(user.uid).get();
          if (doc.exists) {
            profile.value = UserModel.fromMap(doc.id, doc.data()!);
            await _ensureTutorConsistency(user);
            _routeByRole();
            return true;
          } else {
            Get.toNamed(AppRoutes.register, parameters: {
              'email': user.email ?? '',
              'name': user.displayName ?? '',
            });
            return true;
          }
        } on FirebaseException catch (e) {
          error.value = e.message ?? 'Gagal mengakses Firestore. Periksa Rules.';
          return false;
        }
      }
    } on fb.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          error.value = 'Akun tidak ditemukan. Silakan daftar.';
          break;
        case 'wrong-password':
          error.value = 'Password salah. Coba lagi.';
          break;
        case 'invalid-credential':
          error.value = 'Kredensial tidak valid.';
          break;
        default:
          error.value = e.message ?? 'Terjadi kesalahan autentikasi';
      }
      return false;
    } finally {
      loading.value = false;
    }
    return false;
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String role,
    required String name,
    String timezone = 'UTC',
  }) async {
    try {
      loading.value = true;
      error.value = '';
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await ensureProfile(role: role, timezone: timezone, name: name);
      _routeByRole();
      return true;
    } on fb.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          error.value = 'Email sudah terdaftar. Silakan login.';
          break;
        case 'weak-password':
          error.value = 'Password terlalu lemah (minimal 6 karakter).';
          break;
        case 'invalid-email':
          error.value = 'Format email tidak valid.';
          break;
        default:
          error.value = e.message ?? 'Registrasi gagal';
      }
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> signInWithGoogle() async {
    try {
      loading.value = true;
      error.value = '';
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        return false; // cancelled
      }
      final googleAuth = await googleUser.authentication;
      final credential = fb.GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      await _auth.signInWithCredential(credential);

  final user = _auth.currentUser;
  if (user == null) return false;
      final snap = await _db.collection('users').doc(user.uid).get();
      if (snap.exists) {
        profile.value = UserModel.fromMap(snap.id, snap.data()!);
        await _ensureTutorConsistency(user);
        _routeByRole();
        return true;
      } else {
        // Go to register to complete profile (choose role, name)
        Get.toNamed(AppRoutes.register, parameters: {
          'email': user.email ?? '',
          'name': user.displayName ?? '',
          'google': '1',
        });
        return true;
      }
    } catch (e) {
      error.value = e.toString();
      return false;
    } finally {
      loading.value = false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      loading.value = true;
      error.value = '';
      await _auth.sendPasswordResetEmail(email: email);
      return true;
    } on fb.FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'user-not-found':
          error.value = 'Email tidak ditemukan.';
          break;
        case 'invalid-email':
          error.value = 'Format email tidak valid.';
          break;
        default:
          error.value = e.message ?? 'Gagal mengirim tautan reset password';
      }
      return false;
    } finally {
      loading.value = false;
    }
  }

  void _routeByRole() {
    final r = profile.value?.role;
    if (r == 'tutor') {
      Get.offAllNamed(AppRoutes.tutorDashboard);
    } else {
      Get.offAllNamed(AppRoutes.dashboard);
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    Get.offAllNamed(AppRoutes.login);
  }

  // If profile role is tutor, ensure tutors/{uid} exists and has key fields.
  // Do NOT auto-promote parents to tutor to avoid role drift.
  Future<void> _ensureTutorConsistency(fb.User user) async {
    try {
      // Guard: only run when the user role is explicitly tutor
      if (profile.value == null || profile.value!.role != 'tutor') {
        return;
      }
      final tDocRef = _db.collection('tutors').doc(user.uid);
      final tSnap = await tDocRef.get();
      if (!tSnap.exists) {
        // Create tutor doc if missing so parents can discover this tutor
        await tDocRef.set({
          'userId': user.uid,
          'name': profile.value?.name.isNotEmpty == true
              ? profile.value!.name
              : (user.displayName ?? user.email ?? 'Tutor'),
          'subject': 'General',
          'timezone': profile.value?.timezone ?? DateTime.now().timeZoneName,
        }, SetOptions(merge: true));
      }

      if ((await tDocRef.get()).exists) {
        // Ensure tutor doc has minimal fields
        final data = (await tDocRef.get()).data()!;
        final updates = <String, dynamic>{};
        if ((data['userId'] as String?) != user.uid) updates['userId'] = user.uid;
        if ((data['name'] as String?) == null || (data['name'] as String?)!.isEmpty) {
          updates['name'] = profile.value?.name.isNotEmpty == true
              ? profile.value!.name
              : (user.displayName ?? user.email ?? 'Tutor');
        }
        if ((data['timezone'] as String?) == null || (data['timezone'] as String?)!.isEmpty) {
          updates['timezone'] = profile.value?.timezone ?? DateTime.now().timeZoneName;
        }
        if ((data['subject'] as String?) == null || (data['subject'] as String?)!.isEmpty) {
          updates['subject'] = 'General';
        }
        if (updates.isNotEmpty) {
          await tDocRef.set(updates, SetOptions(merge: true));
        }
      }
    } catch (_) {
      // Best-effort sync; ignore if restricted by rules in prototype
    }
  }
}

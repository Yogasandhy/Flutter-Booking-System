import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  FirebaseFirestore get db => _db;

  CollectionReference<Map<String, dynamic>> col(String path) => _db.collection(path);
  DocumentReference<Map<String, dynamic>> doc(String path) => _db.doc(path);

  Future<String> add(String path, Map<String, dynamic> data) async {
    final ref = await col(path).add(data);
    return ref.id;
  }

  Future<void> set(String path, Map<String, dynamic> data, {bool merge = true}) async {
    await doc(path).set(data, SetOptions(merge: merge));
  }

  Future<void> update(String path, Map<String, dynamic> data) async {
    await doc(path).update(data);
  }

  Future<void> delete(String path) async {
    await doc(path).delete();
  }
}

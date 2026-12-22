import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user.dart';

class ProfileService {
  bool get _hasFirebase => Firebase.apps.isNotEmpty;
  final Map<String, User> _localStore = {};

  CollectionReference<Map<String, dynamic>> get _users =>
      FirebaseFirestore.instance.collection('users');

  Future<void> save(String uid, User profile) async {
    if (!_hasFirebase) {
      _localStore[uid] = profile;
      return;
    }
    await _users.doc(uid).set({
      ...profile.toMap(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<User?> get(String uid) async {
    if (!_hasFirebase) return _localStore[uid];
    final snap = await _users.doc(uid).get();
    final data = snap.data();
    return data == null ? null : User.fromMap(data);
  }

  Future<void> update(String uid, Map<String, Object?> data) async {
    if (!_hasFirebase) {
      final existing = _localStore[uid];
      if (existing != null) {
        _localStore[uid] = existing.copyWith(
          name: (data['name'] as String?) ?? existing.name,
          age: (data['age'] as num?)?.toInt() ?? existing.age,
        );
      }
      return;
    }
    await _users.doc(uid).set(data, SetOptions(merge: true));
  }
}

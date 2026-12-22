import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';

class HabitService {
  DocumentReference<Map<String, dynamic>> _userDoc(String uid) {
    return FirebaseFirestore.instance.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> _habitsCol(String uid) {
    return _userDoc(uid).collection('habits');
  }

  CollectionReference<Map<String, dynamic>> _logsCol(String uid) {
    return _userDoc(uid).collection('habit_logs');
  }

  Stream<List<Habit>> watchHabits(String uid) {
    return _habitsCol(uid)
        .orderBy('updatedAt', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => Habit.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<List<HabitLog>> watchLogs(String uid) {
    return _logsCol(uid)
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snap) => snap.docs
              .map((doc) => HabitLog.fromFirestore(doc.id, doc.data()))
              .toList(),
        );
  }

  Future<void> saveHabit(String uid, Habit habit) {
    return _habitsCol(uid).doc(habit.id).set(
          habit.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> deleteHabit(String uid, String habitId) {
    return _habitsCol(uid).doc(habitId).delete();
  }

  Future<void> saveLog(String uid, HabitLog log) {
    return _logsCol(uid).doc(log.id).set(
          log.toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<List<Habit>> fetchHabitsOnce(String uid) async {
    final snap = await _habitsCol(uid)
        .orderBy('updatedAt', descending: true)
        .get();
    return snap.docs
        .map((doc) => Habit.fromFirestore(doc.id, doc.data()))
        .toList();
  }

  Future<List<HabitLog>> fetchLogsOnce(String uid) async {
    final snap = await _logsCol(uid).get();
    return snap.docs
        .map((doc) => HabitLog.fromFirestore(doc.id, doc.data()))
        .toList();
  }
}

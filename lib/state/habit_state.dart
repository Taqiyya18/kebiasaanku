import 'package:flutter/foundation.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/quote.dart';
import '../services/habit_repository.dart';
import '../services/streak_calculator.dart';

class HabitState extends ChangeNotifier {
  HabitState({HabitRepository? repository})
      : _repo = repository ?? HabitRepository();

  final HabitRepository _repo;

  List<Habit> _habits = [];
  List<HabitLog> _logs = [];
  Quote? _dailyQuote;
  bool _isLoading = false;
  bool _isOffline = false;
  int _pendingSyncCount = 0;

  List<Habit> get habits => List.unmodifiable(_habits);
  List<HabitLog> get logs => List.unmodifiable(_logs);
  Quote? get dailyQuote => _dailyQuote;
  bool get isLoading => _isLoading;
  bool get isOffline => _isOffline;
  int get pendingSyncCount => _pendingSyncCount;

  String get todayKey => StreakCalculator.formatDate(DateTime.now());

  bool isCompletedOn(String habitId, String dateKey) {
    final id = HabitLog.buildId(habitId, dateKey);
    return _logs.any((l) => l.id == id && l.completed);
  }

  bool isCompletedToday(String habitId) => isCompletedOn(habitId, todayKey);

  int get completedTodayCount {
    return _habits.where((h) => isCompletedToday(h.id)).length;
  }

  double get todayProgress {
    if (_habits.isEmpty) return 0;
    return completedTodayCount / _habits.length;
  }

  List<HabitLog> logsForHabit(String habitId) {
    return _logs.where((l) => l.habitId == habitId).toList();
  }

  int currentStreakFor(String habitId) {
    return StreakCalculator.currentStreak(logsForHabit(habitId));
  }

  int longestStreakFor(String habitId) {
    return StreakCalculator.longestStreak(logsForHabit(habitId));
  }

  int bestActiveStreak() {
    if (_habits.isEmpty) return 0;
    var best = 0;
    for (final h in _habits) {
      final s = currentStreakFor(h.id);
      if (s > best) best = s;
    }
    return best;
  }

  int weeklyCompletedFor(String habitId) {
    return StreakCalculator.completedInLast7Days(logsForHabit(habitId));
  }

  List<DayStat> weeklyStats() => StreakCalculator.weeklyStats(_logs);

  int weeklyConsistencyPercent() {
    return StreakCalculator.weeklyConsistencyPercent(_habits, _logs);
  }

  int totalCompletedThisWeek() {
    return weeklyStats().fold<int>(0, (sum, d) => sum + d.completedCount);
  }

  Future<void> loadAll(String uid) async {
    _isLoading = true;
    notifyListeners();

    final snapshot = await _repo.loadHabitsAndLogs(uid);
    final quoteRes = await _repo.loadDailyQuote();
    final pending = await _repo.pendingLogCount();

    _habits = snapshot.habits;
    _logs = snapshot.logs;
    _isOffline = snapshot.fromCache;
    _dailyQuote = quoteRes.quote;
    _pendingSyncCount = pending;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> refreshDailyQuote() async {
    final res = await _repo.loadDailyQuote();
    _dailyQuote = res.quote;
    notifyListeners();
  }

  Future<void> saveHabit(String uid, Habit habit) async {
    final idx = _habits.indexWhere((h) => h.id == habit.id);
    if (idx == -1) {
      _habits = [habit, ..._habits];
    } else {
      final updated = List<Habit>.from(_habits);
      updated[idx] = habit;
      _habits = updated;
    }
    notifyListeners();
    await _repo.saveHabit(uid, habit);
  }

  Future<void> deleteHabit(String uid, String habitId) async {
    _habits = _habits.where((h) => h.id != habitId).toList();
    _logs = _logs.where((l) => l.habitId != habitId).toList();
    notifyListeners();
    await _repo.deleteHabit(uid, habitId);
  }

  Future<bool> toggleCheckIn(
    String uid,
    String habitId, {
    String? dateKey,
  }) async {
    final date = dateKey ?? todayKey;
    final id = HabitLog.buildId(habitId, date);
    final nextVal = !isCompletedOn(habitId, date);
    final log = HabitLog(
      id: id,
      habitId: habitId,
      date: date,
      completed: nextVal,
      synced: false,
      updatedAt: DateTime.now().toIso8601String(),
    );

    final updatedLogs = List<HabitLog>.from(_logs);
    final idx = updatedLogs.indexWhere((l) => l.id == id);
    if (idx == -1) {
      updatedLogs.insert(0, log);
    } else {
      updatedLogs[idx] = log;
    }
    _logs = updatedLogs;
    notifyListeners();

    final synced = await _repo.toggleDailyCheckIn(uid, log);
    _pendingSyncCount = await _repo.pendingLogCount();
    _isOffline = !synced;
    notifyListeners();
    return synced;
  }

  Future<int> syncPending(String uid) async {
    final syncedCount = await _repo.syncPendingLogs(uid);
    _pendingSyncCount = await _repo.pendingLogCount();
    if (_pendingSyncCount == 0) _isOffline = false;
    notifyListeners();
    return syncedCount;
  }

  void clear() {
    _habits = [];
    _logs = [];
    _pendingSyncCount = 0;
    _isOffline = false;
    notifyListeners();
  }
}

import '../models/habit.dart';
import '../models/habit_log.dart';

class DayStat {
  final String dateKey;
  final String shortLabel;
  final int completedCount;

  const DayStat({
    required this.dateKey,
    required this.shortLabel,
    required this.completedCount,
  });
}

class StreakCalculator {
  StreakCalculator._();

  static String formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  /// Calculates the active consecutive-day streak ending today or yesterday.
  static int currentStreak(
    List<HabitLog> logs, {
    DateTime? today,
  }) {
    final completedDates = logs
        .where((l) => l.completed)
        .map((l) => l.date)
        .toSet();
    if (completedDates.isEmpty) return 0;

    final now = _dateOnly(today ?? DateTime.now());
    var cursor = completedDates.contains(formatDate(now))
        ? now
        : now.subtract(const Duration(days: 1));

    var streak = 0;
    while (completedDates.contains(formatDate(cursor))) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  /// Calculates the longest consecutive-day streak in history.
  static int longestStreak(List<HabitLog> logs) {
    final dates = logs
        .where((l) => l.completed)
        .map((l) => DateTime.tryParse(l.date))
        .whereType<DateTime>()
        .map(_dateOnly)
        .toSet()
        .toList()
      ..sort();

    if (dates.isEmpty) return 0;

    var best = 1;
    var current = 1;
    for (var i = 1; i < dates.length; i++) {
      final diff = dates[i].difference(dates[i - 1]).inDays;
      if (diff == 1) {
        current++;
        if (current > best) best = current;
      } else {
        current = 1;
      }
    }
    return best;
  }

  /// Counts completed logs for a habit in the last 7 days (inclusive of today).
  static int completedInLast7Days(
    List<HabitLog> logs, {
    DateTime? today,
  }) {
    final now = _dateOnly(today ?? DateTime.now());
    final validDates = List.generate(
      7,
      (i) => formatDate(now.subtract(Duration(days: i))),
    ).toSet();

    return logs
        .where((l) => l.completed && validDates.contains(l.date))
        .map((l) => l.date)
        .toSet()
        .length;
  }

  /// Builds 7-day completion counts across all habits for the bar chart.
  static List<DayStat> weeklyStats(
    List<HabitLog> allLogs, {
    DateTime? today,
  }) {
    const dayNames = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
    final now = _dateOnly(today ?? DateTime.now());

    return List.generate(7, (index) {
      final d = now.subtract(Duration(days: 6 - index));
      final key = formatDate(d);
      final count = allLogs
          .where((l) => l.completed && l.date == key)
          .map((l) => l.habitId)
          .toSet()
          .length;
      return DayStat(
        dateKey: key,
        shortLabel: dayNames[d.weekday - 1],
        completedCount: count,
      );
    });
  }

  /// Calculates weekly consistency percentage (0..100) vs total weekly targets.
  static int weeklyConsistencyPercent(
    List<Habit> habits,
    List<HabitLog> allLogs, {
    DateTime? today,
  }) {
    if (habits.isEmpty) return 0;
    final totalTarget = habits.fold<int>(0, (sum, h) => sum + h.targetPerWeek);
    if (totalTarget <= 0) return 0;

    var totalDone = 0;
    for (final habit in habits) {
      final habitLogs = allLogs.where((l) => l.habitId == habit.id).toList();
      final done = completedInLast7Days(habitLogs, today: today);
      totalDone += done > habit.targetPerWeek ? habit.targetPerWeek : done;
    }

    return ((totalDone / totalTarget) * 100).round().clamp(0, 100);
  }
}

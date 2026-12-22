import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/services/streak_calculator.dart';

HabitLog _log(String date, {bool completed = true, String habitId = 'h1'}) {
  return HabitLog(
    id: HabitLog.buildId(habitId, date),
    habitId: habitId,
    date: date,
    completed: completed,
    synced: true,
    updatedAt: date,
  );
}

void main() {
  final today = DateTime(2026, 12, 22);

  group('StreakCalculator', () {
    test('currentStreak menghitung hari beruntun termasuk hari ini', () {
      final logs = [
        _log('2026-12-22'),
        _log('2026-12-21'),
        _log('2026-12-20'),
        _log('2026-12-18'),
      ];
      expect(StreakCalculator.currentStreak(logs, today: today), 3);
    });

    test('currentStreak tetap aktif jika hari ini belum centang tapi kemarin centang', () {
      final logs = [
        _log('2026-12-21'),
        _log('2026-12-20'),
      ];
      expect(StreakCalculator.currentStreak(logs, today: today), 2);
    });

    test('longestStreak menemukan rangkaian terpanjang dalam riwayat', () {
      final logs = [
        _log('2026-12-01'),
        _log('2026-12-02'),
        _log('2026-12-03'),
        _log('2026-12-04'),
        _log('2026-12-21'),
        _log('2026-12-22'),
      ];
      expect(StreakCalculator.longestStreak(logs), 4);
    });

    test('weeklyConsistencyPercent menghitung persentase capaian target mingguan', () {
      const habits = [
        Habit(
          id: 'h1',
          name: 'Belajar',
          category: 'Belajar',
          targetPerWeek: 4,
          reminderTime: '19:00',
          updatedAt: 't',
        ),
      ];
      final logs = [
        _log('2026-12-22'),
        _log('2026-12-21'),
      ];
      expect(
        StreakCalculator.weeklyConsistencyPercent(habits, logs, today: today),
        50,
      );
    });
  });
}

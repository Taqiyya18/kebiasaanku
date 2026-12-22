import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/services/habit_repository.dart';
import '../helpers/fakes.dart';

void main() {
  late FakeHabitService habitService;
  late FakeQuoteApiService quoteApi;
  late FakeDatabaseHelper db;
  late FakeSettingsStorage settings;
  late HabitRepository repo;

  const sampleHabit = Habit(
    id: 'h1',
    name: 'Belajar Flutter',
    category: 'Belajar',
    targetPerWeek: 5,
    reminderTime: '19:00',
    updatedAt: '2026-12-22',
  );

  setUp(() {
    habitService = FakeHabitService();
    quoteApi = FakeQuoteApiService();
    db = FakeDatabaseHelper();
    settings = FakeSettingsStorage();
    repo = HabitRepository(
      habitService: habitService,
      quoteApi: quoteApi,
      db: db,
      settings: settings,
    );
  });

  group('HabitRepository offline-first', () {
    test('loadHabitsAndLogs online memperbarui cache lokal', () async {
      habitService.remoteHabits.add(sampleHabit);

      final result = await repo.loadHabitsAndLogs('uid-1');

      expect(result.fromCache, isFalse);
      expect(result.habits.length, 1);
      expect(db.habitsCache.length, 1);
    });

    test('loadHabitsAndLogs offline mengembalikan data cache', () async {
      db.habitsCache = [sampleHabit];
      habitService.fail = true;

      final result = await repo.loadHabitsAndLogs('uid-1');

      expect(result.fromCache, isTrue);
      expect(result.habits.single.id, 'h1');
    });

    test('toggleDailyCheckIn offline menyimpan log pending lalu syncPendingLogs menyinkronkan', () async {
      habitService.fail = true;
      const log = HabitLog(
        id: 'h1_2026-12-22',
        habitId: 'h1',
        date: '2026-12-22',
        completed: true,
        updatedAt: '2026-12-22',
      );

      final syncedNow = await repo.toggleDailyCheckIn('uid-1', log);
      expect(syncedNow, isFalse);
      expect(await repo.pendingLogCount(), 1);

      habitService.fail = false;
      final syncedCount = await repo.syncPendingLogs('uid-1');
      expect(syncedCount, 1);
      expect(await repo.pendingLogCount(), 0);
      expect(habitService.remoteLogs.length, 1);
    });

    test('submitOrSaveReflection offline menyimpan draf lalu syncPendingDrafts mengirim', () async {
      quoteApi.fail = true;
      final created = await repo.submitOrSaveReflection('Judul', 'Isi refleksi harian');
      expect(created, isNull);
      expect(await repo.pendingDraftCount(), 1);

      quoteApi.fail = false;
      final count = await repo.syncPendingDrafts();
      expect(count, 1);
      expect(await repo.pendingDraftCount(), 0);
      expect(quoteApi.createdReflections.length, 1);
    });
  });
}

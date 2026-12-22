import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/motivation_post.dart';
import '../models/quote.dart';
import '../storage/database_helper.dart';
import '../storage/settings_storage.dart';
import 'habit_service.dart';
import 'quote_api_service.dart';

class QuoteResult {
  final Quote quote;
  final bool fromCache;

  const QuoteResult({required this.quote, required this.fromCache});
}

class HabitsSnapshotResult {
  final List<Habit> habits;
  final List<HabitLog> logs;
  final bool fromCache;

  const HabitsSnapshotResult({
    required this.habits,
    required this.logs,
    required this.fromCache,
  });
}

/// Offline-first repository combining Firestore, REST API, SQLite, and SharedPreferences.
class HabitRepository {
  HabitRepository({
    HabitService? habitService,
    QuoteApiService? quoteApi,
    DatabaseHelper? db,
    SettingsStorage? settings,
  })  : _habitService = habitService ?? HabitService(),
        _quoteApi = quoteApi ?? QuoteApiService(),
        _db = db ?? DatabaseHelper.instance,
        _settings = settings ?? SettingsStorage();

  final HabitService _habitService;
  final QuoteApiService _quoteApi;
  final DatabaseHelper _db;
  final SettingsStorage _settings;

  Future<HabitsSnapshotResult> loadHabitsAndLogs(String uid) async {
    try {
      final results = await Future.wait([
        _habitService.fetchHabitsOnce(uid),
        _habitService.fetchLogsOnce(uid),
      ]);
      final habits = results[0] as List<Habit>;
      final logs = results[1] as List<HabitLog>;

      await _db.replaceCachedHabits(habits);
      await _db.replaceSyncedLogs(logs);
      final mergedLogs = await _db.getAllLogs();

      return HabitsSnapshotResult(
        habits: habits,
        logs: mergedLogs,
        fromCache: false,
      );
    } catch (_) {
      final cachedHabits = await _db.getCachedHabits();
      final cachedLogs = await _db.getAllLogs();
      return HabitsSnapshotResult(
        habits: cachedHabits,
        logs: cachedLogs,
        fromCache: true,
      );
    }
  }

  Future<void> saveHabit(String uid, Habit habit) async {
    await _db.upsertHabit(habit);
    try {
      await _habitService.saveHabit(uid, habit);
    } catch (_) {
      // Saved locally in SQLite; will sync when online.
    }
  }

  Future<void> deleteHabit(String uid, String habitId) async {
    await _db.deleteCachedHabit(habitId);
    try {
      await _habitService.deleteHabit(uid, habitId);
    } catch (_) {
      // Removed locally; Firestore offline persistence handles retries.
    }
  }

  /// Saves check-in to SQLite first (offline-first), then attempts cloud sync.
  Future<bool> toggleDailyCheckIn(String uid, HabitLog log) async {
    final pendingLog = log.copyWith(synced: false);
    await _db.upsertHabitLog(pendingLog);

    try {
      await _habitService.saveLog(uid, pendingLog);
      await _db.markLogSynced(pendingLog.id);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<int> syncPendingLogs(String uid) async {
    final pending = await _db.getPendingLogs();
    var count = 0;
    for (final log in pending) {
      await _habitService.saveLog(uid, log);
      await _db.markLogSynced(log.id);
      count++;
    }
    return count;
  }

  Future<int> pendingLogCount() => _db.countPendingLogs();

  /// Loads a random quote from REST API, falling back to last cached quote.
  Future<QuoteResult> loadDailyQuote() async {
    try {
      final quote = await _quoteApi.fetchRandomQuote();
      await _settings.saveLastQuote(quote);
      return QuoteResult(quote: quote, fromCache: false);
    } catch (_) {
      final cached = await _settings.getLastQuote();
      if (cached != null) {
        return QuoteResult(quote: cached, fromCache: true);
      }
      return const QuoteResult(
        quote: Quote(
          id: 0,
          quote:
              'Konsistensi kecil setiap hari menghasilkan perubahan besar dalam jangka panjang.',
          author: 'James Clear',
        ),
        fromCache: true,
      );
    }
  }

  Future<List<Quote>> fetchQuotesList() => _quoteApi.fetchQuotes();

  /// Sends reflection via POST; if offline/failed, saves as local SQLite draft.
  Future<MotivationPost?> submitOrSaveReflection(
    String title,
    String body,
  ) async {
    try {
      return await _quoteApi.createReflection(title, body);
    } catch (_) {
      await _db.insertDraftPost(
        MotivationPost(
          title: title,
          body: body,
          createdAt: DateTime.now().toIso8601String(),
          synced: false,
        ),
      );
      return null;
    }
  }

  Future<int> pendingDraftCount() => _db.countPendingDraftPosts();

  Future<int> syncPendingDrafts() async {
    final drafts = await _db.getPendingDraftPosts();
    var count = 0;
    for (final draft in drafts) {
      await _quoteApi.createReflection(draft.title, draft.body);
      await _db.markDraftPostSynced(draft.id!);
      count++;
    }
    return count;
  }
}

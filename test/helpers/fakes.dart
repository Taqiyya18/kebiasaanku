import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/draft.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/models/motivation_post.dart';
import 'package:kebiasaanku/models/post.dart';
import 'package:kebiasaanku/models/quote.dart';
import 'package:kebiasaanku/models/user.dart';
import 'package:kebiasaanku/services/api_service.dart';
import 'package:kebiasaanku/services/auth_service.dart';
import 'package:kebiasaanku/services/habit_repository.dart';
import 'package:kebiasaanku/services/habit_service.dart';
import 'package:kebiasaanku/services/profile_service.dart';
import 'package:kebiasaanku/services/quote_api_service.dart';
import 'package:kebiasaanku/state/account_state.dart';
import 'package:kebiasaanku/state/habit_state.dart';
import 'package:kebiasaanku/state/theme_state.dart';
import 'package:kebiasaanku/storage/database_helper.dart';
import 'package:kebiasaanku/storage/settings_storage.dart';
import 'package:provider/provider.dart';

class FakeAuthService extends Fake implements AuthService {
  AuthUser? signedIn;
  String? errorCode;
  int logoutCalls = 0;

  @override
  AuthUser? get currentUser => signedIn;

  @override
  Future<AuthUser> register(String email, String password) async {
    _throwIfNeeded();
    return signedIn = AuthUser(uid: 'uid-$email', email: email);
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    _throwIfNeeded();
    return signedIn = AuthUser(uid: 'uid-$email', email: email);
  }

  @override
  Future<void> logout() async {
    logoutCalls++;
    signedIn = null;
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    _throwIfNeeded();
  }

  void _throwIfNeeded() {
    final code = errorCode;
    if (code != null) throw fb.FirebaseAuthException(code: code);
  }
}

class FakeProfileService extends Fake implements ProfileService {
  final Map<String, User> store = {};
  final List<Map<String, Object?>> updates = [];
  bool failGet = false;

  @override
  Future<void> save(String uid, User profile) async {
    store[uid] = profile;
  }

  @override
  Future<User?> get(String uid) async {
    if (failGet) throw Exception('offline');
    return store[uid];
  }

  @override
  Future<void> update(String uid, Map<String, Object?> data) async {
    updates.add({'uid': uid, ...data});
  }
}

class FakeHabitService extends Fake implements HabitService {
  final List<Habit> remoteHabits = [];
  final List<HabitLog> remoteLogs = [];
  bool fail = false;

  @override
  Future<List<Habit>> fetchHabitsOnce(String uid) async {
    if (fail) throw Exception('offline');
    return List.of(remoteHabits);
  }

  @override
  Future<List<HabitLog>> fetchLogsOnce(String uid) async {
    if (fail) throw Exception('offline');
    return List.of(remoteLogs);
  }

  @override
  Future<void> saveHabit(String uid, Habit habit) async {
    if (fail) throw Exception('offline');
    final idx = remoteHabits.indexWhere((h) => h.id == habit.id);
    if (idx == -1) {
      remoteHabits.add(habit);
    } else {
      remoteHabits[idx] = habit;
    }
  }

  @override
  Future<void> deleteHabit(String uid, String habitId) async {
    if (fail) throw Exception('offline');
    remoteHabits.removeWhere((h) => h.id == habitId);
  }

  @override
  Future<void> saveLog(String uid, HabitLog log) async {
    if (fail) throw Exception('offline');
    final idx = remoteLogs.indexWhere((l) => l.id == log.id);
    if (idx == -1) {
      remoteLogs.add(log);
    } else {
      remoteLogs[idx] = log;
    }
  }
}

class FakeQuoteApiService extends Fake implements QuoteApiService {
  Quote randomQuote = const Quote(
    id: 1,
    quote: 'Mulai dari langkah kecil hari ini.',
    author: 'Tester',
  );
  List<Quote> quotes = const [];
  bool fail = false;
  final List<List<String>> createdReflections = [];

  @override
  Future<Quote> fetchRandomQuote() async {
    if (fail) throw Exception('offline');
    return randomQuote;
  }

  @override
  Future<List<Quote>> fetchQuotes({int limit = 15}) async {
    if (fail) throw Exception('offline');
    return quotes;
  }

  @override
  Future<MotivationPost> createReflection(String title, String body) async {
    if (fail) throw Exception('offline');
    createdReflections.add([title, body]);
    return MotivationPost(
      id: 101,
      title: title,
      body: body,
      createdAt: '2026-12-22',
      synced: true,
    );
  }
}

class FakeApiService extends Fake implements ApiService {
  List<Post> posts = [];
  bool fail = false;
  final List<List<String>> created = [];

  @override
  Future<List<Post>> fetchPosts() async {
    if (fail) throw Exception('offline');
    return posts;
  }

  @override
  Future<Post> createPost(String title, String body) async {
    if (fail) throw Exception('offline');
    created.add([title, body]);
    return Post(userId: 1, id: 101, title: title, body: body);
  }
}

class FakeDatabaseHelper extends Fake implements DatabaseHelper {
  List<Habit> habitsCache = [];
  List<Post> postsCache = [];
  final List<HabitLog> logs = [];
  final List<MotivationPost> drafts = [];
  final List<Draft> postDrafts = [];
  int _nextDraftId = 1;
  int _nextPostDraftId = 1;

  @override
  Future<void> upsertHabit(Habit habit) async {
    final idx = habitsCache.indexWhere((h) => h.id == habit.id);
    if (idx == -1) {
      habitsCache.add(habit);
    } else {
      habitsCache[idx] = habit;
    }
  }

  @override
  Future<void> replaceCachedHabits(List<Habit> habits) async {
    habitsCache = List.of(habits);
  }

  @override
  Future<List<Habit>> getCachedHabits() async => List.of(habitsCache);

  @override
  Future<void> deleteCachedHabit(String habitId) async {
    habitsCache.removeWhere((h) => h.id == habitId);
    logs.removeWhere((l) => l.habitId == habitId);
  }

  @override
  Future<void> upsertHabitLog(HabitLog log) async {
    final idx = logs.indexWhere((l) => l.id == log.id);
    if (idx == -1) {
      logs.add(log);
    } else {
      logs[idx] = log;
    }
  }

  @override
  Future<void> replaceSyncedLogs(List<HabitLog> remoteLogs) async {
    logs.removeWhere((l) => l.synced);
    for (final l in remoteLogs) {
      if (!logs.any((e) => e.id == l.id)) {
        logs.add(l.copyWith(synced: true));
      }
    }
  }

  @override
  Future<List<HabitLog>> getAllLogs() async => List.of(logs);

  @override
  Future<List<HabitLog>> getPendingLogs() async =>
      logs.where((l) => !l.synced).toList();

  @override
  Future<int> markLogSynced(String id) async {
    final idx = logs.indexWhere((l) => l.id == id);
    if (idx != -1) logs[idx] = logs[idx].copyWith(synced: true);
    return 1;
  }

  @override
  Future<int> countPendingLogs() async =>
      logs.where((l) => !l.synced).length;

  @override
  Future<int> insertDraftPost(MotivationPost post) async {
    final id = _nextDraftId++;
    drafts.add(
      MotivationPost(
        id: id,
        title: post.title,
        body: post.body,
        createdAt: post.createdAt,
        synced: false,
      ),
    );
    return id;
  }

  @override
  Future<List<MotivationPost>> getPendingDraftPosts() async =>
      drafts.where((d) => !d.synced).toList();

  @override
  Future<int> markDraftPostSynced(int id) async {
    final idx = drafts.indexWhere((d) => d.id == id);
    if (idx != -1) {
      final d = drafts[idx];
      drafts[idx] = MotivationPost(
        id: d.id,
        title: d.title,
        body: d.body,
        createdAt: d.createdAt,
        synced: true,
      );
    }
    return 1;
  }

  @override
  Future<int> countPendingDraftPosts() async =>
      drafts.where((d) => !d.synced).length;

  @override
  Future<void> replaceCachedPosts(List<Post> posts) async {
    postsCache = List.of(posts);
  }

  @override
  Future<List<Post>> getCachedPosts() async => List.of(postsCache);

  @override
  Future<int> insertDraft(Draft draft) async {
    final id = _nextPostDraftId++;
    postDrafts.add(
      Draft(
        id: id,
        title: draft.title,
        body: draft.body,
        createdAt: draft.createdAt,
      ),
    );
    return id;
  }

  @override
  Future<List<Draft>> getPendingDrafts() async =>
      postDrafts.where((d) => !d.synced).toList();

  @override
  Future<int> markDraftSynced(int id) async {
    final idx = postDrafts.indexWhere((d) => d.id == id);
    if (idx != -1) {
      final d = postDrafts[idx];
      postDrafts[idx] = Draft(
        id: d.id,
        title: d.title,
        body: d.body,
        createdAt: d.createdAt,
        synced: true,
      );
    }
    return 1;
  }

  @override
  Future<int> countPendingDrafts() async =>
      postDrafts.where((d) => !d.synced).length;
}

class FakeSettingsStorage extends Fake implements SettingsStorage {
  bool dark = false;
  bool reminderEnabled = true;
  String defaultReminderTime = '20:00';
  String? lastEmail;
  Quote? lastQuote;

  @override
  Future<bool> getDarkMode() async => dark;

  @override
  Future<void> setDarkMode(bool value) async => dark = value;

  @override
  Future<bool> getReminderEnabled() async => reminderEnabled;

  @override
  Future<void> setReminderEnabled(bool value) async => reminderEnabled = value;

  @override
  Future<String> getDefaultReminderTime() async => defaultReminderTime;

  @override
  Future<void> setDefaultReminderTime(String time) async =>
      defaultReminderTime = time;

  @override
  Future<String?> getLastEmail() async => lastEmail;

  @override
  Future<void> setLastEmail(String email) async => lastEmail = email;

  @override
  Future<void> clearLastEmail() async => lastEmail = null;

  @override
  Future<Quote?> getLastQuote() async => lastQuote;

  @override
  Future<void> saveLastQuote(Quote quote) async => lastQuote = quote;
}

AccountState makeAccount({
  FakeAuthService? auth,
  FakeProfileService? profiles,
}) {
  return AccountState(
    auth: auth ?? FakeAuthService(),
    profiles: profiles ?? FakeProfileService(),
    tokenProvider: () async => null,
  );
}

HabitState makeHabitState({
  FakeHabitService? habitService,
  FakeQuoteApiService? quoteApi,
  FakeDatabaseHelper? db,
  FakeSettingsStorage? settings,
}) {
  return HabitState(
    repository: HabitRepository(
      habitService: habitService ?? FakeHabitService(),
      quoteApi: quoteApi ?? FakeQuoteApiService(),
      db: db ?? FakeDatabaseHelper(),
      settings: settings ?? FakeSettingsStorage(),
    ),
  );
}

Widget buildTestApp({
  required Widget home,
  required AccountState account,
  ThemeState? theme,
  HabitState? habits,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider.value(value: account),
      ChangeNotifierProvider.value(
        value: theme ?? ThemeState(FakeSettingsStorage()),
      ),
      ChangeNotifierProvider.value(
        value: habits ?? makeHabitState(),
      ),
    ],
    child: MaterialApp(home: home),
  );
}

Widget launcher(Widget page) {
  return Builder(
    builder: (context) => Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          ),
          child: const Text('open'),
        ),
      ),
    ),
  );
}

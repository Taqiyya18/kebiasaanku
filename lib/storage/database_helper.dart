import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/draft.dart';
import '../models/habit.dart';
import '../models/habit_log.dart';
import '../models/motivation_post.dart';
import '../models/post.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<void> _createDataCloudTables(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS posts_cache(
        id INTEGER PRIMARY KEY,
        user_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS drafts(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        created_at TEXT NOT NULL,
        synced INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<Database> _open() async {
    final basePath = await getDatabasesPath();
    final path = join(basePath, 'kebiasaanku.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits_cache(
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            target_per_week INTEGER NOT NULL,
            reminder_time TEXT NOT NULL,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE habit_logs(
            id TEXT PRIMARY KEY,
            habit_id TEXT NOT NULL,
            date TEXT NOT NULL,
            completed INTEGER NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0,
            updated_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE draft_posts(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            created_at TEXT NOT NULL,
            synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await _createDataCloudTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createDataCloudTables(db);
        }
      },
    );
  }

  // ---------- habits_cache ----------
  Future<void> upsertHabit(Habit habit) async {
    final db = await database;
    await db.insert(
      'habits_cache',
      habit.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceCachedHabits(List<Habit> habits) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('habits_cache');
      final batch = txn.batch();
      for (final habit in habits) {
        batch.insert(
          'habits_cache',
          habit.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Habit>> getCachedHabits() async {
    final db = await database;
    final rows = await db.query('habits_cache', orderBy: 'updated_at DESC');
    return rows.map(Habit.fromMap).toList();
  }

  Future<void> deleteCachedHabit(String habitId) async {
    final db = await database;
    await db.delete(
      'habits_cache',
      where: 'id = ?',
      whereArgs: [habitId],
    );
    await db.delete(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
    );
  }

  Future<int> clearCachedHabits() async {
    final db = await database;
    return db.delete('habits_cache');
  }

  Future<int> countCachedHabits() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM habits_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- habit_logs ----------
  Future<void> upsertHabitLog(HabitLog log) async {
    final db = await database;
    await db.insert(
      'habit_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> replaceSyncedLogs(List<HabitLog> remoteLogs) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('habit_logs', where: 'synced = ?', whereArgs: [1]);
      final batch = txn.batch();
      for (final log in remoteLogs) {
        batch.insert(
          'habit_logs',
          log.copyWith(synced: true).toMap(),
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<HabitLog>> getAllLogs() async {
    final db = await database;
    final rows = await db.query('habit_logs', orderBy: 'date DESC');
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<List<HabitLog>> getLogsForHabit(String habitId) async {
    final db = await database;
    final rows = await db.query(
      'habit_logs',
      where: 'habit_id = ?',
      whereArgs: [habitId],
      orderBy: 'date DESC',
    );
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<List<HabitLog>> getPendingLogs() async {
    final db = await database;
    final rows = await db.query(
      'habit_logs',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'updated_at ASC',
    );
    return rows.map(HabitLog.fromMap).toList();
  }

  Future<int> markLogSynced(String id) async {
    final db = await database;
    return db.update(
      'habit_logs',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingLogs() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM habit_logs WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- draft_posts (Motivasi) ----------
  Future<int> insertDraftPost(MotivationPost post) async {
    final db = await database;
    final map = post.toMap()..remove('id');
    return db.insert('draft_posts', map);
  }

  Future<List<MotivationPost>> getPendingDraftPosts() async {
    final db = await database;
    final rows = await db.query(
      'draft_posts',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(MotivationPost.fromMap).toList();
  }

  Future<int> markDraftPostSynced(int id) async {
    final db = await database;
    return db.update(
      'draft_posts',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingDraftPosts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM draft_posts WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  // ---------- Data Cloud: posts_cache & drafts (Praktikum 8 & 9) ----------
  Future<void> replaceCachedPosts(List<Post> posts) async {
    final db = await database;
    await db.transaction((txn) async {
      await txn.delete('posts_cache');
      final batch = txn.batch();
      for (final post in posts) {
        batch.insert('posts_cache', post.toMap());
      }
      await batch.commit(noResult: true);
    });
  }

  Future<List<Post>> getCachedPosts() async {
    final db = await database;
    final rows = await db.query('posts_cache', orderBy: 'id ASC');
    return rows.map(Post.fromMap).toList();
  }

  Future<int> clearCachedPosts() async {
    final db = await database;
    return db.delete('posts_cache');
  }

  Future<int> countCachedPosts() async {
    final db = await database;
    final rows = await db.rawQuery('SELECT COUNT(*) FROM posts_cache');
    return Sqflite.firstIntValue(rows) ?? 0;
  }

  Future<int> insertDraft(Draft draft) async {
    final db = await database;
    final map = draft.toMap()..remove('id');
    return db.insert('drafts', map);
  }

  Future<List<Draft>> getPendingDrafts() async {
    final db = await database;
    final rows = await db.query(
      'drafts',
      where: 'synced = ?',
      whereArgs: [0],
      orderBy: 'id ASC',
    );
    return rows.map(Draft.fromMap).toList();
  }

  Future<int> markDraftSynced(int id) async {
    final db = await database;
    return db.update(
      'drafts',
      {'synced': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> countPendingDrafts() async {
    final db = await database;
    final rows = await db.rawQuery(
      'SELECT COUNT(*) FROM drafts WHERE synced = 0',
    );
    return Sqflite.firstIntValue(rows) ?? 0;
  }
}

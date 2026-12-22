import 'package:flutter_test/flutter_test.dart';
import 'package:kebiasaanku/models/habit.dart';
import 'package:kebiasaanku/models/habit_log.dart';
import 'package:kebiasaanku/models/motivation_post.dart';
import 'package:kebiasaanku/models/quote.dart';
import 'package:kebiasaanku/models/user.dart';

void main() {
  group('User model', () {
    const user = User(
      name: 'Fauzan',
      nim: '22A0000001',
      email: 'fauzan@mail.com',
      age: 20,
      role: 'Mahasiswa',
    );

    test('copyWith hanya mengganti field yang diberikan', () {
      final updated = user.copyWith(name: 'Fauzan M', age: 21);
      expect(updated.name, 'Fauzan M');
      expect(updated.age, 21);
      expect(updated.nim, user.nim);
      expect(updated.email, user.email);
    });

    test('toMap lalu fromMap menghasilkan data sama dan tanpa password', () {
      final map = user.toMap();
      expect(map.containsKey('password'), isFalse);
      final restored = User.fromMap({...map, 'age': 20.0});
      expect(restored.name, user.name);
      expect(restored.age, 20);
    });
  });

  group('Habit & HabitLog models', () {
    const habit = Habit(
      id: 'h1',
      name: 'Belajar Flutter',
      category: 'Belajar',
      targetPerWeek: 5,
      reminderTime: '19:00',
      updatedAt: '2026-12-22',
    );

    test('Habit toMap/fromMap konsisten untuk SQLite', () {
      final restored = Habit.fromMap(habit.toMap());
      expect(restored.id, 'h1');
      expect(restored.targetPerWeek, 5);
      expect(restored.reminderTime, '19:00');
    });

    test('HabitLog menyimpan boolean sebagai 0 atau 1 di SQLite', () {
      const pending = HabitLog(
        id: 'h1_2026-12-22',
        habitId: 'h1',
        date: '2026-12-22',
        completed: true,
        synced: false,
        updatedAt: 't',
      );
      final map = pending.toMap();
      expect(map['completed'], 1);
      expect(map['synced'], 0);
      final restored = HabitLog.fromMap(map);
      expect(restored.completed, isTrue);
      expect(restored.synced, isFalse);
    });
  });

  group('Quote & MotivationPost models', () {
    test('Quote fromJson dan toJson konsisten', () {
      final q = Quote.fromJson({'id': 9, 'quote': 'Tetap konsisten', 'author': 'Ali'});
      expect(q.id, 9);
      expect(q.author, 'Ali');
      expect(q.toJson()['quote'], 'Tetap konsisten');
    });

    test('MotivationPost toJson tidak mengirim id', () {
      const post = MotivationPost(
        id: 10,
        title: 'Refleksi',
        body: 'Hari ini tuntas semua',
        createdAt: 't',
      );
      expect(post.toJson().containsKey('id'), isFalse);
    });
  });
}

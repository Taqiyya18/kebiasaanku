class Habit {
  final String id;
  final String name;
  final String category;
  final int targetPerWeek;
  final String reminderTime;
  final String updatedAt;

  const Habit({
    required this.id,
    required this.name,
    required this.category,
    required this.targetPerWeek,
    required this.reminderTime,
    required this.updatedAt,
  });

  static const List<String> categories = [
    'Belajar',
    'Olahraga',
    'Tidur',
    'Lainnya',
  ];

  Habit copyWith({
    String? id,
    String? name,
    String? category,
    int? targetPerWeek,
    String? reminderTime,
    String? updatedAt,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      targetPerWeek: targetPerWeek ?? this.targetPerWeek,
      reminderTime: reminderTime ?? this.reminderTime,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Map for SQLite (`habits_cache` table uses snake_case).
  Map<String, Object?> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'target_per_week': targetPerWeek,
        'reminder_time': reminderTime,
        'updated_at': updatedAt,
      };

  factory Habit.fromMap(Map<String, Object?> map) => Habit(
        id: map['id'] as String,
        name: map['name'] as String,
        category: (map['category'] as String?) ?? 'Lainnya',
        targetPerWeek: ((map['target_per_week'] as num?) ?? 5).toInt(),
        reminderTime: (map['reminder_time'] as String?) ?? '20:00',
        updatedAt: (map['updated_at'] as String?) ?? '',
      );

  /// Map for Cloud Firestore (`users/{uid}/habits/{habitId}`).
  Map<String, Object?> toFirestore() => {
        'name': name,
        'category': category,
        'targetPerWeek': targetPerWeek,
        'reminderTime': reminderTime,
        'updatedAt': updatedAt,
      };

  factory Habit.fromFirestore(String id, Map<String, Object?> data) => Habit(
        id: id,
        name: (data['name'] as String?) ?? '-',
        category: (data['category'] as String?) ?? 'Lainnya',
        targetPerWeek: ((data['targetPerWeek'] as num?) ?? 5).toInt(),
        reminderTime: (data['reminderTime'] as String?) ?? '20:00',
        updatedAt: data['updatedAt']?.toString() ?? '',
      );
}

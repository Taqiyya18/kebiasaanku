class HabitLog {
  final String id;
  final String habitId;
  final String date; // Format: YYYY-MM-DD
  final bool completed;
  final bool synced;
  final String updatedAt;

  const HabitLog({
    required this.id,
    required this.habitId,
    required this.date,
    required this.completed,
    this.synced = false,
    required this.updatedAt,
  });

  static String buildId(String habitId, String date) => '${habitId}_$date';

  HabitLog copyWith({
    bool? completed,
    bool? synced,
    String? updatedAt,
  }) {
    return HabitLog(
      id: id,
      habitId: habitId,
      date: date,
      completed: completed ?? this.completed,
      synced: synced ?? this.synced,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Map for SQLite (`habit_logs` table). Booleans stored as 1 / 0.
  Map<String, Object?> toMap() => {
        'id': id,
        'habit_id': habitId,
        'date': date,
        'completed': completed ? 1 : 0,
        'synced': synced ? 1 : 0,
        'updated_at': updatedAt,
      };

  factory HabitLog.fromMap(Map<String, Object?> map) => HabitLog(
        id: map['id'] as String,
        habitId: map['habit_id'] as String,
        date: map['date'] as String,
        completed: (map['completed'] as int) == 1,
        synced: (map['synced'] as int) == 1,
        updatedAt: (map['updated_at'] as String?) ?? '',
      );

  /// Map for Cloud Firestore (`users/{uid}/habit_logs/{logId}`).
  Map<String, Object?> toFirestore() => {
        'habitId': habitId,
        'date': date,
        'completed': completed,
        'updatedAt': updatedAt,
      };

  factory HabitLog.fromFirestore(String id, Map<String, Object?> data) =>
      HabitLog(
        id: id,
        habitId: (data['habitId'] as String?) ?? '',
        date: (data['date'] as String?) ?? '',
        completed: data['completed'] == true,
        synced: true,
        updatedAt: data['updatedAt']?.toString() ?? '',
      );
}

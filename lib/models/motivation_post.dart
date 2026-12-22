class MotivationPost {
  final int? id;
  final int userId;
  final String title;
  final String body;
  final String createdAt;
  final bool synced;

  const MotivationPost({
    this.id,
    this.userId = 1,
    required this.title,
    required this.body,
    required this.createdAt,
    this.synced = false,
  });

  factory MotivationPost.fromJson(Map<String, dynamic> json) => MotivationPost(
        id: (json['id'] as num?)?.toInt(),
        userId: ((json['userId'] as num?) ?? 1).toInt(),
        title: (json['title'] as String?) ?? '',
        body: (json['body'] as String?) ?? '',
        createdAt: DateTime.now().toIso8601String(),
        synced: true,
      );

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'created_at': createdAt,
        'synced': synced ? 1 : 0,
      };

  factory MotivationPost.fromMap(Map<String, Object?> map) => MotivationPost(
        id: map['id'] as int?,
        title: map['title'] as String,
        body: map['body'] as String,
        createdAt: map['created_at'] as String,
        synced: (map['synced'] as int) == 1,
      );
}

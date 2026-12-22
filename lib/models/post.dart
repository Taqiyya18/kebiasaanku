class Post {
  final int userId;
  final int id;
  final String title;
  final String body;

  const Post({
    required this.userId,
    required this.id,
    required this.title,
    required this.body,
  });

  factory Post.fromJson(Map<String, dynamic> json) {
    return Post(
      userId: (json['userId'] as num).toInt(),
      id: (json['id'] as num).toInt(),
      title: (json['title'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'title': title,
        'body': body,
      };

  Map<String, Object?> toMap() => {
        'id': id,
        'user_id': userId,
        'title': title,
        'body': body,
      };

  factory Post.fromMap(Map<String, Object?> map) => Post(
        userId: (map['user_id'] as num).toInt(),
        id: (map['id'] as num).toInt(),
        title: (map['title'] as String?) ?? '',
        body: (map['body'] as String?) ?? '',
      );
}

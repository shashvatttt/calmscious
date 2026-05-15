class JournalModel {
  final String? id;
  final String userId;
  final String content;
  final int mood;
  final String privacy;
  final DateTime? createdAt;

  JournalModel({
    this.id,
    required this.userId,
    required this.content,
    required this.mood,
    this.privacy = 'private',
    this.createdAt,
  });

  factory JournalModel.fromJson(Map<String, dynamic> json) {
    return JournalModel(
      id: json['_id'],
      userId: json['userId'] ?? '',
      content: json['content'] ?? '',
      mood: json['mood'] ?? 5,
      privacy: json['privacy'] ?? 'private',
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'userId': userId,
      'content': content,
      'mood': mood,
      'privacy': privacy,
    };
  }
}

class JournalStreak {
  final int currentStreak;
  final int longestStreak;
  final List<DateTime> activeDates;

  JournalStreak({
    required this.currentStreak,
    required this.longestStreak,
    required this.activeDates,
  });

  factory JournalStreak.fromJson(Map<String, dynamic> json) {
    return JournalStreak(
      currentStreak: json['currentStreak'] ?? 0,
      longestStreak: json['longestStreak'] ?? 0,
      activeDates: (json['activeDates'] as List? ?? [])
          .map((e) => DateTime.parse(e))
          .toList(),
    );
  }
}

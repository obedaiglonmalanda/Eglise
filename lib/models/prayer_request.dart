class PrayerRequest {
  const PrayerRequest({
    required this.id,
    required this.authorName,
    required this.category,
    required this.message,
    required this.createdAt,
    this.isAnswered = false,
  });

  final String id;
  final String authorName;
  final String category;
  final String message;
  final DateTime createdAt;
  final bool isAnswered;

  PrayerRequest copyWith({
    bool? isAnswered,
  }) {
    return PrayerRequest(
      id: id,
      authorName: authorName,
      category: category,
      message: message,
      createdAt: createdAt,
      isAnswered: isAnswered ?? this.isAnswered,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authorName': authorName,
        'category': category,
        'message': message,
        'createdAt': createdAt.toIso8601String(),
        'isAnswered': isAnswered,
      };

  factory PrayerRequest.fromJson(Map<String, dynamic> json) {
    return PrayerRequest(
      id: json['id'] as String,
      authorName: json['authorName'] as String,
      category: json['category'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isAnswered: (json['isAnswered'] as bool?) ?? false,
    );
  }
}

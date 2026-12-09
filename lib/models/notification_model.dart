class AppNotification {
  final String id;
  final String userId; // 'admin' or specific student ID or 'all'
  final String title;
  final String message;
  final DateTime date;
  bool isRead;

  AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.date,
    this.isRead = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'message': message,
        'date': date.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json, String docId) => AppNotification(
        id: docId,
        userId: json['userId'] as String? ?? 'all',
        title: json['title'] as String? ?? '',
        message: json['message'] as String? ?? '',
        date: json['date'] != null ? DateTime.tryParse(json['date'] as String) ?? DateTime.now() : DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
      );
}

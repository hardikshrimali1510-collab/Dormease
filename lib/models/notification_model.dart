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
}

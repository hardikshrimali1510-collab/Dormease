import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class StudentNotificationsScreen extends StatelessWidget {
  const StudentNotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final notifications = service.notifications
            .where((n) => n.userId == student?.id || n.userId == 'all')
            .toList();

        final unreadCount = service.getUnreadNotificationCount(student?.id ?? '');

        return Scaffold(
          body: Column(
            children: [
              // Header bar with Mark All as Read
              if (notifications.isNotEmpty)
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$unreadCount Unread Notifications',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.done_all, size: 18),
                        label: const Text('Mark All as Read'),
                        onPressed: () {
                          if (student != null) {
                            service.markNotificationsRead(student.id);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('All notifications marked as read.')),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),

              // Notifications List
              Expanded(
                child: notifications.isEmpty
                    ? const Center(child: Text('No notifications received yet.', style: TextStyle(color: AppTheme.slateText)))
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: notifications.length,
                        itemBuilder: (context, index) {
                          final item = notifications[index];

                          return Card(
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: item.isRead ? Colors.grey.shade200 : Colors.blue.shade100,
                                child: Icon(Icons.notifications, color: item.isRead ? Colors.grey : AppTheme.primaryBlue),
                              ),
                              title: Text(item.title, style: TextStyle(fontWeight: item.isRead ? FontWeight.normal : FontWeight.bold)),
                              subtitle: Text(item.message),
                              trailing: Text(
                                '${item.date.day}/${item.date.month}/${item.date.year}',
                                style: const TextStyle(fontSize: 11, color: Colors.grey),
                              ),
                              onTap: () {
                                service.markNotificationAsRead(item.id);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

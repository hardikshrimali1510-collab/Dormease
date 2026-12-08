import 'package:flutter/material.dart';
import '../services/dorm_service.dart';

class NotificationBadge extends StatelessWidget {
  final DormService service;
  final String userId;

  const NotificationBadge({
    super.key,
    required this.service,
    required this.userId,
  });

  void _showNotificationsModal(BuildContext context) {
    final userNotifications = service.notifications
        .where((n) => n.userId == userId || n.userId == 'all')
        .toList();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  TextButton(
                    onPressed: () {
                      service.markNotificationsRead(userId);
                      Navigator.pop(context);
                    },
                    child: const Text('Mark all read'),
                  ),
                ],
              ),
              const Divider(),
              Expanded(
                child: userNotifications.isEmpty
                    ? const Center(
                        child: Text(
                          'No notifications',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        itemCount: userNotifications.length,
                        itemBuilder: (context, index) {
                          final item = userNotifications[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: item.isRead
                                  ? Colors.grey.shade200
                                  : Colors.blue.shade100,
                              child: Icon(
                                Icons.notifications,
                                color: item.isRead ? Colors.grey : Colors.blue,
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: TextStyle(
                                fontWeight: item.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(item.message),
                            trailing: Text(
                              '${item.date.hour}:${item.date.minute.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontSize: 11, color: Colors.grey),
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

  @override
  Widget build(BuildContext context) {
    final count = service.getUnreadNotificationCount(userId);

    return Stack(
      children: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          onPressed: () => _showNotificationsModal(context),
        ),
        if (count > 0)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';

class AdminMessScreen extends StatelessWidget {
  const AdminMessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final menu = service.messData.todayMenu;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Manage Today\'s Mess Menu', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    ListTile(title: const Text('Breakfast'), subtitle: Text(menu.breakfast)),
                    const Divider(),
                    ListTile(title: const Text('Lunch'), subtitle: Text(menu.lunch)),
                    const Divider(),
                    ListTile(title: const Text('Snacks'), subtitle: Text(menu.snacks)),
                    const Divider(),
                    ListTile(title: const Text('Dinner'), subtitle: Text(menu.dinner)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

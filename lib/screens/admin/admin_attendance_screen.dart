import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/dorm_service.dart';

class AdminAttendanceScreen extends StatelessWidget {
  const AdminAttendanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final students = service.users.where((u) => u.role == UserRole.student).toList();

        return Scaffold(
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: students.length,
            itemBuilder: (context, index) {
              final st = students[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(st.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Room ${st.roomNumber ?? '302'} • Attendance: ${st.attendancePercentage}%'),
                  trailing: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Marked Present for ${st.name}')),
                      );
                    },
                    child: const Text('Mark Present'),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

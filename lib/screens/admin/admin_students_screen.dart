import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirmation_dialog.dart';

class AdminStudentsScreen extends StatelessWidget {
  const AdminStudentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final students = service.users.where((u) => u.role == UserRole.student).toList();

        return Scaffold(
          body: students.isEmpty
              ? const Center(child: Text('No students registered yet.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final st = students[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppTheme.primaryBlue,
                          child: Text(st.name.isNotEmpty ? st.name[0].toUpperCase() : 'S', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        ),
                        title: Text(st.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('Roll: ${st.rollNumber ?? 'DE-2023-104'} • Room: ${st.roomNumber ?? '302'} (${st.block ?? 'Block B'})\nAttendance: ${st.attendancePercentage}%'),
                        trailing: IconButton(
                          icon: const Icon(Icons.person_remove_outlined, color: Colors.red),
                          onPressed: () async {
                            final confirm = await ConfirmationDialog.show(
                              context,
                              title: 'Remove Student',
                              message: 'Are you sure you want to remove ${st.name} from hostel system?',
                            );
                            if (confirm == true) {
                              service.users.removeWhere((u) => u.id == st.id);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Student removed successfully.')),
                              );
                            }
                          },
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

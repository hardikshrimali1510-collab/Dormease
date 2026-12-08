import 'package:flutter/material.dart';
import '../../models/notice_model.dart';
import '../../services/dorm_service.dart';

class AdminNoticesScreen extends StatelessWidget {
  const AdminNoticesScreen({super.key});

  void _showAddNoticeModal(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    NoticeCategory category = NoticeCategory.general;
    bool isImportant = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 20),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Publish New Notice', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                TextFormField(controller: titleController, decoration: const InputDecoration(labelText: 'Notice Title *')),
                const SizedBox(height: 12),
                TextFormField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description *')),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      DormService().addNotice(
                        title: titleController.text.trim(),
                        description: descController.text.trim(),
                        priority: 'High',
                        category: category,
                        isImportant: isImportant,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Publish Notice'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final notices = service.notices;

        return Scaffold(
          body: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: notices.length,
            itemBuilder: (context, index) {
              final n = notices[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(n.description),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => service.deleteNotice(n.id),
                  ),
                ),
              );
            },
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showAddNoticeModal(context),
            icon: const Icon(Icons.add),
            label: const Text('Add Notice'),
          ),
        );
      },
    );
  }
}

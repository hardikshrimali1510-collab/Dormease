import 'package:flutter/material.dart';
import '../../models/complaint_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class StudentComplaintsScreen extends StatefulWidget {
  const StudentComplaintsScreen({super.key});

  @override
  State<StudentComplaintsScreen> createState() => _StudentComplaintsScreenState();
}

class _StudentComplaintsScreenState extends State<StudentComplaintsScreen> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  ComplaintCategory _category = ComplaintCategory.wifi;
  final String _priority = 'Medium';

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _showRaiseComplaintModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Raise Maintenance Complaint', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                DropdownButtonFormField<ComplaintCategory>(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: const [
                    DropdownMenuItem(value: ComplaintCategory.wifi, child: Text('WiFi / Internet')),
                    DropdownMenuItem(value: ComplaintCategory.electrical, child: Text('Electrical')),
                    DropdownMenuItem(value: ComplaintCategory.plumbing, child: Text('Plumbing')),
                    DropdownMenuItem(value: ComplaintCategory.furniture, child: Text('Furniture')),
                    DropdownMenuItem(value: ComplaintCategory.cleaning, child: Text('Cleaning')),
                    DropdownMenuItem(value: ComplaintCategory.ac, child: Text('AC / Ventilation')),
                    DropdownMenuItem(value: ComplaintCategory.other, child: Text('Other')),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _category = val);
                  },
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Issue Title *', hintText: 'e.g. Fan not working'),
                ),
                const SizedBox(height: 12),

                TextFormField(
                  controller: _descController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description', hintText: 'Describe the issue...'),
                ),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    if (_titleController.text.trim().isNotEmpty) {
                      DormService().createComplaint(
                        category: _category,
                        title: _titleController.text.trim(),
                        description: _descController.text.trim(),
                        priority: _priority,
                      );
                      _titleController.clear();
                      _descController.clear();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Complaint submitted successfully!'), backgroundColor: Colors.green),
                      );
                    }
                  },
                  child: const Text('Submit Complaint'),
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
    final student = service.currentUser;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final myComplaints = service.complaints.where((c) => c.studentId == student?.id).toList();

        return Scaffold(
          body: myComplaints.isEmpty
              ? const Center(
                  child: Text('No complaints submitted yet.', style: TextStyle(color: AppTheme.slateText)),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: myComplaints.length,
                  itemBuilder: (context, index) {
                    final c = myComplaints[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(c.categoryName, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                                StatusBadge.forStatus(c.statusText),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(c.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                            const SizedBox(height: 4),
                            Text(c.description, style: const TextStyle(color: AppTheme.slateText)),
                            if (c.adminResponse != null) ...[
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                                child: Text('Admin Response: ${c.adminResponse}', style: const TextStyle(fontSize: 12, color: AppTheme.primaryBlue)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _showRaiseComplaintModal(context),
            icon: const Icon(Icons.add),
            label: const Text('Raise Complaint'),
          ),
        );
      },
    );
  }
}

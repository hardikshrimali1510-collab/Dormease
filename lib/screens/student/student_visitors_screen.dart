import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class StudentVisitorsScreen extends StatefulWidget {
  const StudentVisitorsScreen({super.key});

  @override
  State<StudentVisitorsScreen> createState() => _StudentVisitorsScreenState();
}

class _StudentVisitorsScreenState extends State<StudentVisitorsScreen> {
  final _visitorNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _relationController = TextEditingController();
  final _purposeController = TextEditingController();

  void _requestVisitorPass(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20, right: 20, top: 20,
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Request Visitor Pass', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),

                TextFormField(controller: _visitorNameController, decoration: const InputDecoration(labelText: 'Visitor Full Name *')),
                const SizedBox(height: 12),
                TextFormField(controller: _phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Visitor Phone Number *')),
                const SizedBox(height: 12),
                TextFormField(controller: _relationController, decoration: const InputDecoration(labelText: 'Relation with Student *', hintText: 'e.g. Father, Brother')),
                const SizedBox(height: 12),
                TextFormField(controller: _purposeController, decoration: const InputDecoration(labelText: 'Purpose of Visit')),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: () {
                    if (_visitorNameController.text.trim().isNotEmpty) {
                      DormService().addVisitorRequest(
                        visitorName: _visitorNameController.text.trim(),
                        phone: _phoneController.text.trim(),
                        relation: _relationController.text.trim(),
                        visitDate: DateTime.now().add(const Duration(days: 1)),
                        visitTime: '04:00 PM',
                        purpose: _purposeController.text.trim(),
                      );
                      _visitorNameController.clear();
                      _phoneController.clear();
                      _relationController.clear();
                      _purposeController.clear();
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Visitor pass requested!'), backgroundColor: Colors.green),
                      );
                    }
                  },
                  child: const Text('Submit Visitor Request'),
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
        final myVisitors = service.visitors.where((v) => v.studentId == student?.id).toList();

        return Scaffold(
          body: myVisitors.isEmpty
              ? const Center(child: Text('No visitor passes requested yet.', style: TextStyle(color: AppTheme.slateText)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: myVisitors.length,
                  itemBuilder: (context, index) {
                    final v = myVisitors[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      child: ListTile(
                        title: Text(v.visitorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${v.relation} • ${v.visitTime}\nPurpose: ${v.purpose}'),
                        trailing: StatusBadge.forStatus(v.statusText),
                      ),
                    );
                  },
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _requestVisitorPass(context),
            icon: const Icon(Icons.add),
            label: const Text('Request Visitor Pass'),
          ),
        );
      },
    );
  }
}

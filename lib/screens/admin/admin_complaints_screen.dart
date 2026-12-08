import 'package:flutter/material.dart';
import '../../models/complaint_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class AdminComplaintsScreen extends StatelessWidget {
  const AdminComplaintsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final complaints = service.complaints;

        return Scaffold(
          body: complaints.isEmpty
              ? const Center(child: Text('No complaints submitted.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: complaints.length,
                  itemBuilder: (context, index) {
                    final c = complaints[index];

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
                                Text('${c.categoryName} • Room ${c.roomNumber}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                                StatusBadge.forStatus(c.statusText),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text('Student: ${c.studentName}', style: const TextStyle(fontWeight: FontWeight.w600)),
                            Text('Issue: ${c.title}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                            Text(c.description, style: const TextStyle(color: AppTheme.slateText)),
                            const SizedBox(height: 10),

                            if (c.status != ComplaintStatus.resolved && c.status != ComplaintStatus.closed)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: () {
                                      service.updateComplaintStatus(
                                        c.id,
                                        ComplaintStatus.resolved,
                                        response: 'Issue inspected and resolved by hostel maintenance staff.',
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    child: const Text('Mark Resolved'),
                                  ),
                                ],
                              ),
                          ],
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

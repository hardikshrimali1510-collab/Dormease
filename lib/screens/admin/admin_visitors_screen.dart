import 'package:flutter/material.dart';
import '../../models/visitor_model.dart';
import '../../services/dorm_service.dart';
import '../../widgets/status_badge.dart';

class AdminVisitorsScreen extends StatelessWidget {
  const AdminVisitorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final visitors = service.visitors;

        return Scaffold(
          body: visitors.isEmpty
              ? const Center(child: Text('No visitor requests.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: visitors.length,
                  itemBuilder: (context, index) {
                    final v = visitors[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Visitor: ${v.visitorName} (${v.relation})', style: const TextStyle(fontWeight: FontWeight.bold)),
                                StatusBadge.forStatus(v.statusText),
                              ],
                            ),
                            Text('Student: ${v.studentName} (Room ${v.roomNumber})'),
                            Text('Purpose: ${v.purpose}'),
                            const SizedBox(height: 10),

                            if (v.status == VisitorStatus.pending)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  ElevatedButton(
                                    onPressed: () => service.updateVisitorStatus(v.id, VisitorStatus.approved),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    child: const Text('Approve Pass'),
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

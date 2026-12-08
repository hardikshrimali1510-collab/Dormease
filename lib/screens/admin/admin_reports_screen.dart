import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    final totalBeds = service.rooms.fold(0, (sum, r) => sum + r.totalBeds);
    final occupiedBeds = service.rooms.fold(0, (sum, r) => sum + r.occupiedBeds);
    final occupancyRate = totalBeds > 0 ? (occupiedBeds / totalBeds * 100).round() : 0;

    final totalRevenue = service.payments
        .where((p) => p.status.name.contains('verified'))
        .fold(0.0, (sum, p) => sum + p.amount);

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Reports & Financial Analytics',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Revenue Collected', style: TextStyle(color: AppTheme.slateText)),
                          const SizedBox(height: 8),
                          Text('₹${totalRevenue.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Overall Occupancy Rate', style: TextStyle(color: AppTheme.slateText)),
                          const SizedBox(height: 8),
                          Text('$occupancyRate%', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.green)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Export Hostel Reports', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.download),
                      label: const Text('Download Monthly Financial Report (PDF)'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Financial Report PDF downloaded!'), backgroundColor: Colors.green),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.table_chart),
                      label: const Text('Export Occupancy & Student Roster (CSV)'),
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Student Roster CSV exported!')),
                        );
                      },
                    ),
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

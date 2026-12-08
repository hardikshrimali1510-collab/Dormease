import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class AdminPaymentsScreen extends StatelessWidget {
  const AdminPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final allPayments = service.payments;

        return Scaffold(
          body: allPayments.isEmpty
              ? const Center(child: Text('No payment submissions.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: allPayments.length,
                  itemBuilder: (context, index) {
                    final p = allPayments[index];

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
                                Text('ID: ${p.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                StatusBadge.forStatus(p.statusText),
                              ],
                            ),
                            const Divider(),
                            Text('Student: ${p.studentName}'),
                            Text('Room ${p.roomNumber} • Method: ${p.methodName}'),
                            if (p.transactionId != null) Text('Tx Ref ID: ${p.transactionId}'),
                            Text('Amount: ₹${p.amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryBlue)),
                            const SizedBox(height: 12),

                            if (p.status == PaymentStatus.submitted)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () {
                                      service.rejectPayment(p.id, 'Payment receipt unverified');
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Payment rejected'), backgroundColor: Colors.red),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text('Reject Payment'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      service.verifyPayment(p.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Payment Verified! Booking Confirmed & Room Bed Occupied.'), backgroundColor: Colors.green),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    child: const Text('Verify Payment'),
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

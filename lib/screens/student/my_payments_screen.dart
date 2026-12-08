import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'digital_receipt_screen.dart';

class MyPaymentsScreen extends StatelessWidget {
  const MyPaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final myPayments = service.payments
            .where((p) => p.studentId == student?.id)
            .toList();

        return Scaffold(
          body: myPayments.isEmpty
              ? const Center(
                  child: Text(
                    'No payment history found.',
                    style: TextStyle(color: AppTheme.slateText),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: myPayments.length,
                  itemBuilder: (context, index) {
                    final p = myPayments[index];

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
                                Text(
                                  'Payment ${p.id}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                StatusBadge.forStatus(p.statusText),
                              ],
                            ),
                            const Divider(),
                            Text('Room ${p.roomNumber} • Package: ${p.packageName}'),
                            Text('Method: ${p.methodName}'),
                            if (p.transactionId != null) Text('Tx ID: ${p.transactionId}'),
                            Text('Date: ${p.paymentDate.day}/${p.paymentDate.month}/${p.paymentDate.year}'),
                            const SizedBox(height: 8),
                            Text(
                              'Amount: ₹${p.amount.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                            const SizedBox(height: 12),

                            if (p.status == PaymentStatus.verified)
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  icon: const Icon(Icons.receipt_long),
                                  label: const Text('View & Print Digital Receipt'),
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) => DigitalReceiptScreen(payment: p),
                                      ),
                                    );
                                  },
                                ),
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

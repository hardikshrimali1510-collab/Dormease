import 'package:flutter/material.dart';
import '../../models/payment_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class DigitalReceiptScreen extends StatelessWidget {
  final PaymentModel payment;

  const DigitalReceiptScreen({super.key, required this.payment});

  @override
  Widget build(BuildContext context) {
    final student = DormService().currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Official Digital Receipt')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            // Receipt Document Container
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
                border: Border.all(color: AppTheme.cardBorderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Logo & Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.apartment_rounded, color: AppTheme.primaryBlue, size: 36),
                          SizedBox(width: 8),
                          Text(
                            'DormEase',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade50,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.green),
                        ),
                        child: const Text(
                          'PAID & VERIFIED',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Dormitory & Hostel Payment Receipt',
                    style: TextStyle(fontSize: 12, color: AppTheme.slateText),
                  ),
                  const Divider(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Receipt No:', style: TextStyle(color: AppTheme.slateText, fontSize: 12)),
                          Text(payment.id, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Date:', style: TextStyle(color: AppTheme.slateText, fontSize: 12)),
                          Text('${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}'),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  _receiptRow('Student Name:', student?.name ?? payment.studentName),
                  _receiptRow('Roll Number:', student?.rollNumber ?? 'DE-2023-104'),
                  _receiptRow('Room Number:', payment.roomNumber),
                  _receiptRow('Package Duration:', payment.packageName),
                  _receiptRow('Payment Method:', payment.methodName),
                  if (payment.transactionId != null)
                    _receiptRow('Transaction Ref ID:', payment.transactionId!),

                  const Divider(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Paid Amount:',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '₹${payment.amount.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryBlue,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  const Center(
                    child: Text(
                      'This is a computer-generated receipt for DormEase Hostel.',
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Download / Print Actions
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.print),
                    label: const Text('Print Receipt'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Printing receipt...')),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.download),
                    label: const Text('Download PDF'),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Receipt PDF downloaded!'), backgroundColor: Colors.green),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _receiptRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.slateText, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/payment_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class PaymentScreen extends StatefulWidget {
  final BookingModel booking;

  const PaymentScreen({super.key, required this.booking});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PaymentMethod _selectedMethod = PaymentMethod.upi;

  final _txController = TextEditingController();
  final _chequeNumController = TextEditingController();
  final _bankNameController = TextEditingController();
  final _bankRefController = TextEditingController();

  @override
  void dispose() {
    _txController.dispose();
    _chequeNumController.dispose();
    _bankNameController.dispose();
    _bankRefController.dispose();
    super.dispose();
  }

  void _submitPayment() {
    final service = DormService();

    service.submitPayment(
      bookingId: widget.booking.id,
      method: _selectedMethod,
      amount: widget.booking.totalAmount,
      transactionId: _txController.text.trim(),
      chequeNumber: _chequeNumController.text.trim(),
      bankName: _bankNameController.text.trim(),
      bankRefNumber: _bankRefController.text.trim(),
    );

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 8),
            Text('Payment Submitted'),
          ],
        ),
        content: const Text(
          'Your payment details have been submitted. Status is now PAYMENT VERIFICATION. Admin will verify your payment shortly.',
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              Navigator.pop(context); // Back to my bookings
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Submit Payment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Amount Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Text('Total Amount Payable', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(
                    '₹${widget.booking.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                  ),
                  Text('Booking ID: ${widget.booking.id} • Room ${widget.booking.roomNumber}', style: const TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text('Select Payment Method', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),

            DropdownButtonFormField<PaymentMethod>(
              initialValue: _selectedMethod,
              decoration: const InputDecoration(prefixIcon: Icon(Icons.payment)),
              items: const [
                DropdownMenuItem(value: PaymentMethod.upi, child: Text('UPI / QR Code')),
                DropdownMenuItem(value: PaymentMethod.cash, child: Text('Cash at Hostel Office')),
                DropdownMenuItem(value: PaymentMethod.cheque, child: Text('Cheque')),
                DropdownMenuItem(value: PaymentMethod.bankTransfer, child: Text('Bank Transfer (IMPS/NEFT)')),
                DropdownMenuItem(value: PaymentMethod.card, child: Text('Credit / Debit Card (Mock)')),
              ],
              onChanged: (val) {
                if (val != null) setState(() => _selectedMethod = val);
              },
            ),
            const SizedBox(height: 20),

            // Dynamic Payment Inputs based on selected method
            if (_selectedMethod == PaymentMethod.upi) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(Icons.qr_code_2, size: 100, color: AppTheme.primaryBlue),
                      const SizedBox(height: 8),
                      const Text('DormEase Official UPI ID:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SelectableText('dormease@bank', style: TextStyle(fontSize: 18, color: AppTheme.primaryBlue, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _txController,
                        decoration: const InputDecoration(
                          labelText: 'UPI Transaction Reference ID *',
                          hintText: 'e.g., 987654321000',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (_selectedMethod == PaymentMethod.cash) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Icon(Icons.store, size: 60, color: Colors.green),
                      const SizedBox(height: 8),
                      const Text('Pay Cash at Hostel Office', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text('Please deposit cash at Block A Accounts Counter between 9 AM and 5 PM.', textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ] else if (_selectedMethod == PaymentMethod.cheque) ...[
              TextFormField(
                controller: _chequeNumController,
                decoration: const InputDecoration(labelText: 'Cheque Number *'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _bankNameController,
                decoration: const InputDecoration(labelText: 'Bank Name *'),
              ),
            ] else if (_selectedMethod == PaymentMethod.bankTransfer) ...[
              TextFormField(
                controller: _bankRefController,
                decoration: const InputDecoration(labelText: 'IMPS/NEFT Reference Number *'),
              ),
            ] else ...[
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Safe Mock Card Payment Interface. Click Submit to simulate payment.'),
                ),
              ),
            ],

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submitPayment,
                child: const Text('Submit Payment for Verification'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

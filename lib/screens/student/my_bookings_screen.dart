import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';
import 'payment_screen.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  BookingStatus? _selectedStatusFilter;

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        var myBookings = service.bookings
            .where((b) => b.studentId == student?.id)
            .toList();

        if (_selectedStatusFilter != null) {
          myBookings = myBookings
              .where((b) => b.status == _selectedStatusFilter)
              .toList();
        }

        return Scaffold(
          body: Column(
            children: [
              // Status Filter Tabs
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All'),
                        selected: _selectedStatusFilter == null,
                        onSelected: (_) => setState(() => _selectedStatusFilter = null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Pending Approval'),
                        selected: _selectedStatusFilter == BookingStatus.pending,
                        onSelected: (_) => setState(() => _selectedStatusFilter = BookingStatus.pending),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Payment Required'),
                        selected: _selectedStatusFilter == BookingStatus.approved ||
                            _selectedStatusFilter == BookingStatus.paymentRequired,
                        onSelected: (_) => setState(() => _selectedStatusFilter = BookingStatus.approved),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Confirmed'),
                        selected: _selectedStatusFilter == BookingStatus.confirmed,
                        onSelected: (_) => setState(() => _selectedStatusFilter = BookingStatus.confirmed),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Rejected'),
                        selected: _selectedStatusFilter == BookingStatus.rejected,
                        onSelected: (_) => setState(() => _selectedStatusFilter = BookingStatus.rejected),
                      ),
                    ],
                  ),
                ),
              ),

              // Bookings List
              Expanded(
                child: myBookings.isEmpty
                    ? const Center(
                        child: Text(
                          'No bookings found matching selected filter.',
                          style: TextStyle(color: AppTheme.slateText),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: myBookings.length,
                        itemBuilder: (context, index) {
                          final bk = myBookings[index];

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
                                        'Booking ${bk.id}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),
                                      StatusBadge.forStatus(bk.statusText),
                                    ],
                                  ),
                                  const Divider(),
                                  Text('Room ${bk.roomNumber} (${bk.block}) • ${bk.categoryName}'),
                                  const SizedBox(height: 4),
                                  Text('Package: ${bk.packageName}'),
                                  Text('Check-in: ${bk.checkInDate.day}/${bk.checkInDate.month}/${bk.checkInDate.year} at ${bk.checkInTime}'),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Amount: ₹${bk.totalAmount.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: AppTheme.primaryBlue,
                                    ),
                                  ),
                                  if (bk.status == BookingStatus.rejected && bk.rejectionReason != null) ...[
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      color: Colors.red.shade50,
                                      child: Text(
                                        'Rejection Reason: ${bk.rejectionReason}',
                                        style: const TextStyle(color: Colors.red),
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),

                                  // Pay Now button if status is APPROVED or PAYMENT REQUIRED
                                  if (bk.status == BookingStatus.approved ||
                                      bk.status == BookingStatus.paymentRequired)
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton.icon(
                                        icon: const Icon(Icons.payment),
                                        label: const Text('Pay Now'),
                                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => PaymentScreen(booking: bk),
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
              ),
            ],
          ),
        );
      },
    );
  }
}

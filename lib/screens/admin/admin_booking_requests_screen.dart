import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../services/dorm_service.dart';
import '../../widgets/status_badge.dart';

class AdminBookingRequestsScreen extends StatelessWidget {
  const AdminBookingRequestsScreen({super.key});

  void _showRejectDialog(BuildContext context, String bookingId) {
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Booking Request'),
        content: TextField(
          controller: reasonController,
          decoration: const InputDecoration(
            labelText: 'Rejection Reason *',
            hintText: 'e.g. Room under maintenance',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (reasonController.text.trim().isNotEmpty) {
                DormService().rejectBooking(bookingId, reasonController.text.trim());
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Booking request rejected.'), backgroundColor: Colors.red),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final allBookings = service.bookings;

        return Scaffold(
          body: allBookings.isEmpty
              ? const Center(child: Text('No booking requests recorded.'))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: allBookings.length,
                  itemBuilder: (context, index) {
                    final bk = allBookings[index];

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
                                Text('ID: ${bk.id}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                StatusBadge.forStatus(bk.statusText),
                              ],
                            ),
                            const Divider(),
                            Text('Student: ${bk.studentName} (${bk.studentEmail})'),
                            Text('Room ${bk.roomNumber} (${bk.block}) • ${bk.categoryName}'),
                            Text('Package: ${bk.packageName} • Amount: ₹${bk.totalAmount.toStringAsFixed(0)}'),
                            const SizedBox(height: 12),

                            if (bk.status == BookingStatus.pending)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  OutlinedButton(
                                    onPressed: () => _showRejectDialog(context, bk.id),
                                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text('Reject'),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton(
                                    onPressed: () {
                                      service.approveBooking(bk.id);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Booking Approved! Payment Required status sent to student.'), backgroundColor: Colors.green),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                                    child: const Text('Approve Booking'),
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

import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class MyRoomScreen extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const MyRoomScreen({super.key, required this.onNavigateToTab});

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;
    final rawRoom = student?.roomNumber;
    final rawBlock = student?.block;

    final bool hasAssignedRoom = rawRoom != null &&
        rawRoom.isNotEmpty &&
        rawRoom != 'Unassigned' &&
        rawRoom != 'Not Assigned' &&
        rawBlock != null &&
        rawBlock != 'Unassigned';

    if (!hasAssignedRoom) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.meeting_room_outlined, size: 64, color: AppTheme.primaryBlue),
              ),
              const SizedBox(height: 20),
              const Text(
                'No Room Booked Yet',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
              ),
              const SizedBox(height: 10),
              const Text(
                'You have not booked or been assigned a hostel room yet. Browse available rooms and submit a booking request for warden approval.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppTheme.slateText, height: 1.4),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                icon: const Icon(Icons.search_outlined),
                label: const Text('Find & Book a Room'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => onNavigateToTab(2), // Find a Room Tab
              ),
            ],
          ),
        ),
      );
    }

    final roomNo = rawRoom;
    final block = rawBlock;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Room Header Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Room $roomNo',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.darkNavyText,
                            ),
                          ),
                          Text(
                            '$block • Floor 3',
                            style: const TextStyle(fontSize: 14, color: AppTheme.slateText),
                          ),
                        ],
                      ),
                      StatusBadge.forStatus('OCCUPIED'),
                    ],
                  ),
                  const Divider(height: 24),

                  _detailRow('Room Category:', 'Deluxe Twin-Sharing'),
                  _detailRow('Booking Type:', 'Monthly Subscription'),
                  _detailRow('Check-in Date:', '01 September 2026'),
                  _detailRow('Next Payment Date:', '01 October 2026'),
                  _detailRow('Monthly Rent:', '₹7,500'),
                  _detailRow('Security Deposit:', '₹5,000 (Paid)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Roommates Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.people_outline, color: AppTheme.primaryBlue, size: 20),
                      SizedBox(width: 8),
                      Text('Roommates', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.primaryBlue,
                      child: Text('K', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text(student?.name ?? 'Karan Sharma', style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: const Text('Primary Resident • You'),
                    trailing: const StatusBadge(
                      text: 'YOU',
                      backgroundColor: Colors.blue,
                      textColor: Colors.white,
                    ),
                  ),
                  const Divider(height: 12),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: Colors.teal,
                      child: Text('A', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    title: Text('Aarav Mehta', style: TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('B.Tech CSE • Bed 2'),
                    trailing: StatusBadge(
                      text: 'OCCUPIED',
                      backgroundColor: Colors.green,
                      textColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Room Facilities Card
          Card(
            elevation: 1,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.widgets_outlined, color: AppTheme.primaryBlue, size: 20),
                      SizedBox(width: 8),
                      Text('Included Room Facilities', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 16),

                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: const [
                      _FacilityChip(icon: Icons.ac_unit, label: 'Split AC'),
                      _FacilityChip(icon: Icons.wifi, label: 'High-Speed Wi-Fi'),
                      _FacilityChip(icon: Icons.restaurant, label: 'Mess Food Included'),
                      _FacilityChip(icon: Icons.king_bed, label: 'Bed & Mattress'),
                      _FacilityChip(icon: Icons.bathtub_outlined, label: 'Attached Bathroom'),
                      _FacilityChip(icon: Icons.cleaning_services_outlined, label: 'Daily Housekeeping'),
                      _FacilityChip(icon: Icons.lock_outlined, label: 'Personal Locker'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.handyman_outlined),
                  label: const Text('Raise Complaint'),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => onNavigateToTab(5), // Complaints
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.payment),
                  label: const Text('Pay Dues'),
                  style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                  onPressed: () => onNavigateToTab(7), // Payments
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.slateText)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
        ],
      ),
    );
  }
}

class _FacilityChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _FacilityChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppTheme.primaryBlue),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppTheme.primaryBlue)),
        ],
      ),
    );
  }
}

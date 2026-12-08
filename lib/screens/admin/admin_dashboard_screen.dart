import 'package:flutter/material.dart';
import '../../models/booking_model.dart';
import '../../models/notice_model.dart';
import '../../models/payment_model.dart';
import '../../models/room_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_stat_card.dart';
import '../../widgets/status_badge.dart';

class AdminDashboardScreen extends StatelessWidget {
  final Function(int) onNavigate;

  const AdminDashboardScreen({super.key, required this.onNavigate});

  String _formatCurrency(double amount) {
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(0)}';
  }

  void _showAddStudentModal(BuildContext context) {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController(text: 'password123');
    final rollController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.person_add_outlined, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Add New Student'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full Name *')),
              const SizedBox(height: 12),
              TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email Address *')),
              const SizedBox(height: 12),
              TextField(controller: passwordController, obscureText: true, decoration: const InputDecoration(labelText: 'Default Password *')),
              const SizedBox(height: 12),
              TextField(controller: rollController, decoration: const InputDecoration(labelText: 'Roll Number')),
              const SizedBox(height: 12),
              TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Phone Number')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isNotEmpty && emailController.text.trim().isNotEmpty) {
                final success = DormService().signup(
                  name: nameController.text.trim(),
                  email: emailController.text.trim(),
                  password: passwordController.text,
                  rollNumber: rollController.text.trim(),
                  phone: phoneController.text.trim(),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Student account created successfully!' : 'Email already exists.'),
                    backgroundColor: success ? Colors.green : Colors.red,
                  ),
                );
              }
            },
            child: const Text('Create Student'),
          ),
        ],
      ),
    );
  }

  void _showAddRoomModal(BuildContext context) {
    final roomNoController = TextEditingController();
    final blockController = TextEditingController(text: 'Block A');
    final monthlyPriceController = TextEditingController(text: '5000');
    final bedsController = TextEditingController(text: '2');
    RoomCategory category = RoomCategory.standard;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.meeting_room_outlined, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Add New Room'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: roomNoController, decoration: const InputDecoration(labelText: 'Room Number *', hintText: 'e.g. A-104')),
              const SizedBox(height: 12),
              TextField(controller: blockController, decoration: const InputDecoration(labelText: 'Block Name *')),
              const SizedBox(height: 12),
              DropdownButtonFormField<RoomCategory>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: RoomCategory.standard, child: Text('Standard')),
                  DropdownMenuItem(value: RoomCategory.deluxe, child: Text('Deluxe')),
                  DropdownMenuItem(value: RoomCategory.premium, child: Text('Premium / Executive')),
                ],
                onChanged: (val) { if (val != null) category = val; },
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: TextField(controller: bedsController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Total Beds'))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: monthlyPriceController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Monthly Price (₹)'))),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (roomNoController.text.trim().isNotEmpty) {
                final monthlyPrice = double.tryParse(monthlyPriceController.text) ?? 5000;
                final totalBeds = int.tryParse(bedsController.text) ?? 2;

                DormService().addRoom(
                  RoomModel(
                    id: 'rm_${DateTime.now().millisecondsSinceEpoch}',
                    roomNumber: roomNoController.text.trim(),
                    block: blockController.text.trim(),
                    floor: 1,
                    category: category,
                    totalBeds: totalBeds,
                    occupiedBeds: 0,
                    priceHourly6: monthlyPrice * 0.05,
                    priceHourly12: monthlyPrice * 0.08,
                    priceHourly24: monthlyPrice * 0.12,
                    priceMonthly: monthlyPrice,
                    price6Months: monthlyPrice * 5.5,
                    priceYearly: monthlyPrice * 10.5,
                    facilities: ['Bed', 'Fan', 'Study Desk', 'Common Bathroom'],
                    description: 'Newly created room.',
                    rules: 'Hostel decorum applies.',
                    imageUrl: 'https://images.unsplash.com/photo-1555854877-bab0e564b8d5?q=80&w=800',
                  ),
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Room created successfully!'), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text('Create Room'),
          ),
        ],
      ),
    );
  }

  void _showCreateNoticeModal(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    NoticeCategory category = NoticeCategory.general;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.campaign_outlined, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Publish New Notice'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Notice Title *')),
              const SizedBox(height: 12),
              TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Notice Description *')),
              const SizedBox(height: 12),
              DropdownButtonFormField<NoticeCategory>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: NoticeCategory.general, child: Text('General')),
                  DropdownMenuItem(value: NoticeCategory.maintenance, child: Text('Maintenance')),
                  DropdownMenuItem(value: NoticeCategory.mess, child: Text('Mess')),
                  DropdownMenuItem(value: NoticeCategory.hostelRules, child: Text('Hostel Rules')),
                ],
                onChanged: (val) { if (val != null) category = val; },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                DormService().addNotice(
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  priority: 'High',
                  category: category,
                  isImportant: true,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notice published!'), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text('Publish Notice'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    // Calculate real dynamic application statistics
    final totalBeds = service.rooms.fold(0, (sum, r) => sum + r.totalBeds);
    final occupiedBeds = service.rooms.fold(0, (sum, r) => sum + r.occupiedBeds);
    final availableBeds = totalBeds - occupiedBeds;

    final pendingBookings = service.bookings.where((b) => b.status == BookingStatus.pending).length;

    final totalRevenue = service.payments
        .where((p) => p.status == PaymentStatus.verified)
        .fold(0.0, (sum, p) => sum + p.amount);

    final occupancyRate = totalBeds > 0 ? (occupiedBeds / totalBeds * 100).round() : 0;
    final availableRate = 100 - occupancyRate;

    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. TOP STATISTICS ROW (5 Compact Clickable Cards)
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              int crossAxisCount = 5;
              if (width < 700) {
                crossAxisCount = 2;
              } else if (width < 1100) {
                crossAxisCount = 3;
              }

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: width >= 1100 ? 2.1 : 1.8,
                children: [
                  AdminCompactStatCard(
                    title: 'Total Beds',
                    value: '$totalBeds',
                    icon: Icons.king_bed_outlined,
                    color: Colors.blue,
                    onTap: () => onNavigate(2), // Rooms Page
                  ),
                  AdminCompactStatCard(
                    title: 'Occupied',
                    value: '$occupiedBeds',
                    icon: Icons.bed,
                    color: Colors.green,
                    onTap: () => onNavigate(2), // Rooms Page
                  ),
                  AdminCompactStatCard(
                    title: 'Available',
                    value: '$availableBeds',
                    icon: Icons.meeting_room_outlined,
                    color: Colors.orange,
                    onTap: () => onNavigate(2), // Rooms Page
                  ),
                  AdminCompactStatCard(
                    title: 'Revenue',
                    value: _formatCurrency(totalRevenue),
                    icon: Icons.account_balance_wallet_outlined,
                    color: Colors.purple,
                    onTap: () => onNavigate(4), // Payments Page
                  ),
                  AdminCompactStatCard(
                    title: 'Pending',
                    value: '$pendingBookings',
                    icon: Icons.pending_actions_outlined,
                    color: Colors.amber.shade900,
                    onTap: () => onNavigate(3), // Bookings Page
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // 2. MAIN CONTENT SPLIT (65% Occupancy Overview / 35% Quick Actions)
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 65,
                  child: _buildOccupancyOverviewCard(
                    totalBeds,
                    occupiedBeds,
                    availableBeds,
                    occupancyRate,
                    availableRate,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 35,
                  child: _buildQuickActionsCard(context),
                ),
              ],
            )
          else ...[
            _buildOccupancyOverviewCard(
              totalBeds,
              occupiedBeds,
              availableBeds,
              occupancyRate,
              availableRate,
            ),
            const SizedBox(height: 16),
            _buildQuickActionsCard(context),
          ],

          const SizedBox(height: 20),

          // 3. RECENT BOOKING REQUESTS (Full Width Table)
          _buildRecentBookingRequestsCard(context, service),
        ],
      ),
    );
  }

  // --- Occupancy Overview Card ---
  Widget _buildOccupancyOverviewCard(
    int total,
    int occupied,
    int available,
    int occRate,
    int availRate,
  ) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorderColor, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.pie_chart_outline, color: AppTheme.primaryBlue, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Occupancy Overview',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavyText,
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$occRate% Occupied',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Visual Progress Bar Chart
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 18,
                child: Row(
                  children: [
                    Expanded(
                      flex: occupied > 0 ? occupied : 1,
                      child: Container(color: Colors.green),
                    ),
                    Expanded(
                      flex: available > 0 ? available : 1,
                      child: Container(color: Colors.orange.shade300),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Summary Metrics Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _occupancyMetricTile('Total Capacity', '$total Beds', Colors.blue),
                _occupancyMetricTile('Occupied Beds', '$occupied Beds ($occRate%)', Colors.green),
                _occupancyMetricTile('Available Beds', '$available Beds ($availRate%)', Colors.orange),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _occupancyMetricTile(String label, String value, Color color) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(radius: 4, backgroundColor: color),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.slateText)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
        ),
      ],
    );
  }

  // --- Quick Actions Card ---
  Widget _buildQuickActionsCard(BuildContext context) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorderColor, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.flash_on_outlined, color: AppTheme.primaryBlue, size: 22),
                SizedBox(width: 8),
                Text(
                  'Quick Actions',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkNavyText,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            _quickActionButton(
              icon: Icons.person_add_outlined,
              label: 'Add Student',
              color: AppTheme.primaryBlue,
              onTap: () => _showAddStudentModal(context),
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.add_home_work_outlined,
              label: 'Add Room',
              color: Colors.green,
              onTap: () => _showAddRoomModal(context),
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.campaign_outlined,
              label: 'Create Notice',
              color: Colors.purple,
              onTap: () => _showCreateNoticeModal(context),
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.bookmark_border_outlined,
              label: 'View Bookings',
              color: Colors.orange.shade800,
              onTap: () => onNavigate(3), // Bookings Tab
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        icon: Icon(icon, size: 18, color: color),
        label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 12),
          side: BorderSide(color: color.withValues(alpha: 0.4)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onTap,
      ),
    );
  }

  // --- Recent Booking Requests Card ---
  Widget _buildRecentBookingRequestsCard(BuildContext context, DormService service) {
    final recentBookings = service.bookings.take(5).toList();

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorderColor, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.history_outlined, color: AppTheme.primaryBlue, size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Recent Booking Requests',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkNavyText,
                      ),
                    ),
                  ],
                ),
                TextButton.icon(
                  onPressed: () => onNavigate(3), // Bookings Page
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('View All Bookings'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            recentBookings.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text('No booking requests found.', style: TextStyle(color: AppTheme.slateText)),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width >= 900
                          ? MediaQuery.of(context).size.width - 320
                          : 700,
                      child: DataTable(
                        columnSpacing: 18,
                        horizontalMargin: 8,
                        columns: const [
                          DataColumn(label: Text('Student', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Room', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Package', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: recentBookings.map((bk) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(bk.studentName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                                    Text(bk.studentEmail, style: const TextStyle(fontSize: 11, color: AppTheme.slateText)),
                                  ],
                                ),
                              ),
                              DataCell(Text('Room ${bk.roomNumber}', style: const TextStyle(fontSize: 13))),
                              DataCell(Text(bk.packageName, style: const TextStyle(fontSize: 13))),
                              DataCell(Text('₹${bk.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryBlue))),
                              DataCell(StatusBadge.forStatus(bk.statusText)),
                              DataCell(
                                ElevatedButton(
                                  onPressed: () => onNavigate(3), // Bookings tab
                                  style: ElevatedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    minimumSize: const Size(60, 30),
                                  ),
                                  child: const Text('View', style: TextStyle(fontSize: 12)),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}

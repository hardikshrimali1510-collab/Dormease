import 'package:flutter/material.dart';
import '../../models/complaint_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/admin_stat_card.dart';
import '../../widgets/status_badge.dart';

class StudentHomeDashboard extends StatelessWidget {
  final Function(int) onNavigateToTab;

  const StudentHomeDashboard({
    super.key,
    required this.onNavigateToTab,
  });

  void _showRaiseComplaintModal(BuildContext context) {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    ComplaintCategory category = ComplaintCategory.wifi;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.handyman_outlined, color: AppTheme.primaryBlue),
            SizedBox(width: 8),
            Text('Raise Maintenance Issue'),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<ComplaintCategory>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Issue Category'),
                items: const [
                  DropdownMenuItem(value: ComplaintCategory.wifi, child: Text('WiFi / Internet')),
                  DropdownMenuItem(value: ComplaintCategory.electrical, child: Text('Electrical')),
                  DropdownMenuItem(value: ComplaintCategory.plumbing, child: Text('Plumbing')),
                  DropdownMenuItem(value: ComplaintCategory.furniture, child: Text('Furniture')),
                  DropdownMenuItem(value: ComplaintCategory.cleaning, child: Text('Cleaning')),
                  DropdownMenuItem(value: ComplaintCategory.ac, child: Text('AC / Ventilation')),
                ],
                onChanged: (val) { if (val != null) category = val; },
              ),
              const SizedBox(height: 12),
              TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Issue Title *', hintText: 'e.g., Tap leaking')),
              const SizedBox(height: 12),
              TextField(controller: descController, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.trim().isNotEmpty) {
                DormService().createComplaint(
                  category: category,
                  title: titleController.text.trim(),
                  description: descController.text.trim(),
                  priority: 'Medium',
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Maintenance complaint raised!'), backgroundColor: Colors.green),
                );
              }
            },
            child: const Text('Submit Complaint'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;

    final rawRoom = student?.roomNumber;
    final rawBlock = student?.block;
    final bool hasAssignedRoom = rawRoom != null &&
        rawRoom.isNotEmpty &&
        rawRoom != 'Unassigned' &&
        rawBlock != null &&
        rawBlock != 'Unassigned';

    final roomDisplay = hasAssignedRoom ? '$rawRoom ($rawBlock)' : 'No Room Booked Yet';
    final calculatedPct = service.calculateStudentAttendancePercentage(student?.id ?? '');
    final attendance = calculatedPct != null ? '${calculatedPct.toStringAsFixed(0)}%' : '0%';
    final messDues = student?.messDues.toStringAsFixed(0) ?? '0';
    final noticeCount = service.notices.length;

    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. COMPACT RESPONSIVE STUDENT STATISTICS GRID
          LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              int crossAxisCount = 5;
              double childAspectRatio = 2.0;

              if (width < 600) {
                crossAxisCount = 1;
                childAspectRatio = 2.8;
              } else if (width < 900) {
                crossAxisCount = 2;
                childAspectRatio = 2.4;
              } else if (width < 1200) {
                crossAxisCount = 3;
                childAspectRatio = 2.2;
              } else {
                crossAxisCount = 5;
                childAspectRatio = 2.0;
              }

              return GridView.count(
                crossAxisCount: crossAxisCount,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: childAspectRatio,
                children: [
                  AdminCompactStatCard(
                    title: 'My Room',
                    value: roomDisplay,
                    icon: Icons.meeting_room_outlined,
                    color: Colors.blue,
                    onTap: () => onNavigateToTab(1), // My Room Page
                  ),
                  AdminCompactStatCard(
                    title: 'Attendance',
                    value: '$attendance%',
                    icon: Icons.fact_check_outlined,
                    color: Colors.green,
                    onTap: () => onNavigateToTab(6), // Attendance Page
                  ),
                  AdminCompactStatCard(
                    title: 'Mess Dues',
                    value: '₹$messDues',
                    icon: Icons.restaurant,
                    color: Colors.orange,
                    onTap: () => onNavigateToTab(7), // Payments Page
                  ),
                  AdminCompactStatCard(
                    title: 'Booking',
                    value: 'Active',
                    icon: Icons.bookmark_added_outlined,
                    color: Colors.purple,
                    onTap: () => onNavigateToTab(3), // My Bookings Page
                  ),
                  AdminCompactStatCard(
                    title: 'Notices',
                    value: '$noticeCount New',
                    icon: Icons.campaign_outlined,
                    color: Colors.amber.shade900,
                    onTap: () => onNavigateToTab(4), // Notices Page
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // 2. MAIN CONTENT SPLIT (65% My Stay Overview / 35% Quick Actions)
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 65,
                  child: _buildMyStayOverviewCard(context, hasAssignedRoom, rawRoom, rawBlock),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 35,
                  child: _buildQuickActionsCard(context),
                ),
              ],
            )
          else ...[
            _buildMyStayOverviewCard(context, hasAssignedRoom, rawRoom, rawBlock),
            const SizedBox(height: 16),
            _buildQuickActionsCard(context),
          ],

          const SizedBox(height: 20),

          // 3. LATEST NOTICES (Full Width Card)
          _buildLatestNoticesCard(context, service),
        ],
      ),
    );
  }

  // --- My Stay Overview Card ---
  Widget _buildMyStayOverviewCard(BuildContext context, bool hasRoom, String? roomNo, String? blockName) {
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
                const Flexible(
                  child: Row(
                    children: [
                      Icon(Icons.home_work_outlined, color: AppTheme.primaryBlue, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'My Stay Overview',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavyText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge.forStatus(hasRoom ? 'ACTIVE STAY' : 'NO ROOM BOOKED YET'),
              ],
            ),
            const Divider(height: 24),

            Row(
              children: [
                Expanded(child: _overviewItem('Assigned Room:', hasRoom ? 'Room $roomNo • $blockName' : 'No Room Booked Yet')),
                Expanded(child: _overviewItem('Room Category:', hasRoom ? 'Deluxe Twin-Sharing' : 'N/A')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _overviewItem('Check-in Date:', hasRoom ? '01 Sep 2026' : 'N/A')),
                Expanded(child: _overviewItem('Booking Package:', hasRoom ? 'Monthly Subscription' : 'N/A')),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _overviewItem('Next Payment Date:', hasRoom ? '01 Oct 2026' : 'N/A')),
                Expanded(child: _overviewItem('Monthly Rent:', hasRoom ? '₹7,500' : '₹0')),
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: hasRoom
                  ? OutlinedButton.icon(
                      icon: const Icon(Icons.meeting_room_outlined, size: 18),
                      label: const Text('View Room Details →'),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: AppTheme.primaryBlue),
                      ),
                      onPressed: () => onNavigateToTab(1),
                    )
                  : ElevatedButton.icon(
                      icon: const Icon(Icons.search_outlined, size: 18),
                      label: const Text('Book a Room →'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppTheme.primaryBlue,
                      ),
                      onPressed: () => onNavigateToTab(2),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _overviewItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.slateText),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                Icon(Icons.bolt_outlined, color: AppTheme.primaryBlue, size: 22),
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
              icon: Icons.search,
              label: 'Find a Room',
              color: AppTheme.primaryBlue,
              onTap: () => onNavigateToTab(2), // Find a Room
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.bookmark_border_outlined,
              label: 'My Bookings',
              color: Colors.indigo,
              onTap: () => onNavigateToTab(3), // My Bookings
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.payment,
              label: 'Pay Dues',
              color: Colors.green,
              onTap: () => onNavigateToTab(7), // Payments
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.handyman_outlined,
              label: 'Raise Complaint',
              color: Colors.red,
              onTap: () => _showRaiseComplaintModal(context),
            ),
            const SizedBox(height: 10),

            _quickActionButton(
              icon: Icons.campaign_outlined,
              label: 'View Notices',
              color: Colors.purple,
              onTap: () => onNavigateToTab(4), // Notices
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

  // --- Latest Notices Card ---
  Widget _buildLatestNoticesCard(BuildContext context, DormService service) {
    final recentNotices = service.notices.take(3).toList();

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
                const Flexible(
                  child: Row(
                    children: [
                      Icon(Icons.campaign, color: AppTheme.primaryBlue, size: 22),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Latest Notices & Announcements',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavyText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                TextButton.icon(
                  onPressed: () => onNavigateToTab(4), // Notices Tab
                  icon: const Icon(Icons.arrow_forward, size: 16),
                  label: const Text('View All Notices'),
                ),
              ],
            ),
            const Divider(height: 20),

            recentNotices.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Text('No announcements posted yet.', style: TextStyle(color: AppTheme.slateText)),
                  )
                : Column(
                    children: recentNotices.map((n) {
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade50,
                          child: const Icon(Icons.announcement_outlined, color: AppTheme.primaryBlue, size: 20),
                        ),
                        title: Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                        subtitle: Text(
                          n.description,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppTheme.slateText),
                        ),
                        trailing: Text(
                          '${n.date.day}/${n.date.month}/${n.date.year}',
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        onTap: () => onNavigateToTab(4), // Notices Tab
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }
}

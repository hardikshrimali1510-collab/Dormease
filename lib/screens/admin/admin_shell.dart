import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/notification_badge.dart';
import 'admin_attendance_screen.dart';
import 'admin_booking_requests_screen.dart';
import 'admin_complaints_screen.dart';
import 'admin_dashboard_screen.dart';
import 'admin_mess_screen.dart';
import 'admin_notices_screen.dart';
import 'admin_payments_screen.dart';
import 'admin_reports_screen.dart';
import 'admin_rooms_screen.dart';
import 'admin_rules_screen.dart';
import 'admin_settings_screen.dart';
import 'admin_students_screen.dart';
import 'admin_visitors_screen.dart';

class AdminShell extends StatefulWidget {
  final int initialTabIndex;

  const AdminShell({super.key, this.initialTabIndex = 0});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialTabIndex;
  }

  void _navigateToTab(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  Widget _getAdminScreen() {
    switch (_selectedIndex) {
      case 0:
        return AdminDashboardScreen(onNavigate: _navigateToTab);
      case 1:
        return const AdminStudentsScreen();
      case 2:
        return const AdminRoomsScreen();
      case 3:
        return const AdminBookingRequestsScreen();
      case 4:
        return const AdminPaymentsScreen();
      case 5:
        return const AdminComplaintsScreen();
      case 6:
        return const AdminAttendanceScreen();
      case 7:
        return const AdminMessScreen();
      case 8:
        return const AdminNoticesScreen();
      case 9:
        return const AdminVisitorsScreen();
      case 10:
        return const AdminRulesScreen();
      case 11:
        return const AdminReportsScreen();
      case 12:
        return const AdminSettingsScreen();
      default:
        return AdminDashboardScreen(onNavigate: _navigateToTab);
    }
  }

  String _getTabTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Dashboard';
      case 1:
        return 'Students Management';
      case 2:
        return 'Room Management';
      case 3:
        return 'Booking Requests';
      case 4:
        return 'Payments';
      case 5:
        return 'Complaints';
      case 6:
        return 'Attendance';
      case 7:
        return 'Mess Management';
      case 8:
        return 'Notices';
      case 9:
        return 'Visitors';
      case 10:
        return 'Notifications & Rules';
      case 11:
        return 'Reports & Analytics';
      case 12:
        return 'Admin Settings';
      default:
        return 'Dashboard';
    }
  }

  String _getTabSubtitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Overview of your dormitory';
      case 1:
        return 'Manage resident student records and assignments';
      case 2:
        return 'Manage hostel rooms, beds, and availability';
      case 3:
        return 'Approve or reject student room booking requests';
      case 4:
        return 'Verify student fee payments and receipts';
      case 5:
        return 'Track and resolve maintenance issues';
      case 6:
        return 'Student daily attendance logs';
      case 7:
        return 'Mess menu schedule and subscription fees';
      case 8:
        return 'Publish notices and emergency announcements';
      case 9:
        return 'Approve or check-in visitor passes';
      case 10:
        return 'System notifications and hostel policies';
      case 11:
        return 'Occupancy statistics and financial reports';
      case 12:
        return 'Configure dormitory portal settings';
      default:
        return 'Overview of your dormitory';
    }
  }

  void _showGlobalSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _AdminGlobalSearchDelegate(onNavigate: _navigateToTab),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          drawer: isDesktop ? null : Drawer(child: _buildSidebarContent(service, isDrawer: true)),
          appBar: isDesktop
              ? null
              : AppBar(
                  title: Text(_getTabTitle()),
                  backgroundColor: AppTheme.darkNavyText,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _showGlobalSearch(context),
                    ),
                    NotificationBadge(service: service, userId: 'admin'),
                  ],
                ),
          body: Row(
            children: [
              // 1. Fixed Left Sidebar (230px wide on Desktop)
              if (isDesktop)
                SizedBox(
                  width: 230,
                  child: Container(
                    color: AppTheme.darkNavyText,
                    child: _buildSidebarContent(service, isDrawer: false),
                  ),
                ),

              // 2. Main Content Area (Top Header + Body)
              Expanded(
                child: Column(
                  children: [
                    // Compact Top Header (Desktop & Tablet)
                    if (isDesktop) _buildTopHeader(context, service),

                    // Active Page Screen
                    Expanded(
                      child: Container(
                        color: AppTheme.backgroundColor,
                        child: _getAdminScreen(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- Compact Top Header ---
  Widget _buildTopHeader(BuildContext context, DormService service) {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppTheme.cardBorderColor, width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Page Title & Subtitle
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _getTabTitle(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.darkNavyText,
                ),
              ),
              Text(
                _getTabSubtitle(),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.slateText,
                ),
              ),
            ],
          ),

          // Right: Search, Notifications, Admin Profile
          Row(
            children: [
              // Quick Search Input / Button
              InkWell(
                onTap: () => _showGlobalSearch(context),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.cardBorderColor),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, size: 18, color: AppTheme.slateText),
                      SizedBox(width: 6),
                      Text(
                        'Search...',
                        style: TextStyle(fontSize: 12, color: AppTheme.slateText),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),

              // Notifications Badge
              NotificationBadge(service: service, userId: 'admin'),

              const SizedBox(width: 16),
              const VerticalDivider(indent: 14, endIndent: 14),
              const SizedBox(width: 12),

              // Admin Avatar & Name
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.admin_panel_settings,
                      size: 20,
                      color: AppTheme.primaryBlue,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chief Warden',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.darkNavyText,
                        ),
                      ),
                      Text(
                        'Admin',
                        style: TextStyle(fontSize: 10, color: AppTheme.slateText),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Sidebar Content ---
  Widget _buildSidebarContent(DormService service, {required bool isDrawer}) {
    return Column(
      children: [
        // Sidebar Branding Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          alignment: Alignment.centerLeft,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.apartment_rounded,
                  size: 24,
                  color: AppTheme.primaryBlue,
                ),
              ),
              const SizedBox(width: 10),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DormEase',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Admin Panel',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const Divider(color: Color(0xFF334155), height: 1),

        // Sidebar Navigation Links List
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            children: [
              _sidebarNavItem(0, Icons.dashboard_outlined, 'Dashboard', isDrawer),
              _sidebarNavItem(1, Icons.people_outline, 'Students', isDrawer),
              _sidebarNavItem(2, Icons.meeting_room_outlined, 'Rooms', isDrawer),
              _sidebarNavItem(3, Icons.assignment_outlined, 'Bookings', isDrawer),
              _sidebarNavItem(4, Icons.payments_outlined, 'Payments', isDrawer),
              _sidebarNavItem(5, Icons.handyman_outlined, 'Complaints', isDrawer),
              _sidebarNavItem(6, Icons.fact_check_outlined, 'Attendance', isDrawer),
              _sidebarNavItem(7, Icons.restaurant_outlined, 'Mess', isDrawer),
              _sidebarNavItem(8, Icons.campaign_outlined, 'Notices', isDrawer),
              _sidebarNavItem(9, Icons.group_outlined, 'Visitors', isDrawer),
              _sidebarNavItem(10, Icons.notifications_none_outlined, 'Notifications', isDrawer),
              _sidebarNavItem(11, Icons.bar_chart_outlined, 'Reports', isDrawer),
              _sidebarNavItem(12, Icons.settings_outlined, 'Settings', isDrawer),
            ],
          ),
        ),

        const Divider(color: Color(0xFF334155), height: 1),

        // Bottom Logout Item
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: InkWell(
            onTap: () async {
              final navigator = Navigator.of(context);
              final confirm = await ConfirmationDialog.show(
                context,
                title: 'Logout',
                message: 'Are you sure you want to logout?',
              );
              if (confirm == true && mounted) {
                if (isDrawer) navigator.pop();
                try {
                  await FirebaseAuth.instance.signOut();
                } catch (_) {}
                service.logout();
                navigator.pushReplacementNamed('/login');
              }
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Row(
                children: [
                  Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
                  SizedBox(width: 12),
                  Text(
                    'Logout',
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _sidebarNavItem(int index, IconData icon, String title, bool isDrawer) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: InkWell(
        onTap: () {
          if (isDrawer) Navigator.pop(context);
          _navigateToTab(index);
        },
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? Colors.white : const Color(0xFF94A3B8),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFFCBD5E1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Quick Global Search Delegate ---
class _AdminGlobalSearchDelegate extends SearchDelegate {
  final Function(int) onNavigate;

  _AdminGlobalSearchDelegate({required this.onNavigate});

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(icon: const Icon(Icons.clear), onPressed: () => query = ''),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => close(context, null));
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    final service = DormService();
    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      return const Center(child: Text('Type to search students, rooms, bookings, or payments...'));
    }

    final matchedRooms = service.rooms.where((r) => r.roomNumber.toLowerCase().contains(q) || r.block.toLowerCase().contains(q)).toList();
    final matchedStudents = service.users.where((u) => u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q)).toList();
    final matchedBookings = service.bookings.where((b) => b.id.toLowerCase().contains(q) || b.studentName.toLowerCase().contains(q)).toList();

    return ListView(
      children: [
        if (matchedRooms.isNotEmpty) ...[
          const ListTile(title: Text('Rooms', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
          ...matchedRooms.map((r) => ListTile(
                title: Text('Room ${r.roomNumber} (${r.block})'),
                subtitle: Text('Category: ${r.categoryName} • ${r.occupiedBeds}/${r.totalBeds} Beds'),
                onTap: () {
                  close(context, null);
                  onNavigate(2); // Rooms Tab
                },
              )),
        ],
        if (matchedStudents.isNotEmpty) ...[
          const ListTile(title: Text('Students', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
          ...matchedStudents.map((s) => ListTile(
                title: Text(s.name),
                subtitle: Text(s.email),
                onTap: () {
                  close(context, null);
                  onNavigate(1); // Students Tab
                },
              )),
        ],
        if (matchedBookings.isNotEmpty) ...[
          const ListTile(title: Text('Bookings', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
          ...matchedBookings.map((b) => ListTile(
                title: Text('Booking ${b.id} - ${b.studentName}'),
                subtitle: Text('Room ${b.roomNumber} • Status: ${b.statusText}'),
                onTap: () {
                  close(context, null);
                  onNavigate(3); // Bookings Tab
                },
              )),
        ],
      ],
    );
  }
}

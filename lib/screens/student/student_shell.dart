import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/confirmation_dialog.dart';
import '../../widgets/notification_badge.dart';
import 'my_bookings_screen.dart';
import 'my_payments_screen.dart';
import 'my_room_screen.dart';
import 'notices_screen.dart';
import 'room_listing_screen.dart';

import 'student_attendance_screen.dart';
import 'student_complaints_screen.dart';
import 'student_home_dashboard.dart';
import 'student_mess_screen.dart';
import 'student_notifications_screen.dart';
import 'student_profile_screen.dart';
import 'student_settings_screen.dart';

class StudentShell extends StatefulWidget {
  final int initialTabIndex;

  const StudentShell({super.key, this.initialTabIndex = 0});

  @override
  State<StudentShell> createState() => _StudentShellState();
}

class _StudentShellState extends State<StudentShell> {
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

  Widget _getScreenWidget() {
    switch (_selectedIndex) {
      case 0:
        return StudentHomeDashboard(onNavigateToTab: _navigateToTab);
      case 1:
        return MyRoomScreen(onNavigateToTab: _navigateToTab);
      case 2:
        return const RoomListingScreen();
      case 3:
        return const MyBookingsScreen();
      case 4:
        return const NoticesScreen();
      case 5:
        return const StudentComplaintsScreen();
      case 6:
        return const StudentAttendanceScreen();
      case 7:
        return const MyPaymentsScreen();
      case 8:
        return const StudentMessScreen();
      case 9:
        return const StudentProfileScreen();
      case 10:
        return const StudentNotificationsScreen();
      case 11:
        return const StudentSettingsScreen();
      default:
        return StudentHomeDashboard(onNavigateToTab: _navigateToTab);
    }
  }

  String _getTabTitle() {
    switch (_selectedIndex) {
      case 0:
        return 'Home';
      case 1:
        return 'My Room';
      case 2:
        return 'Find a Room';
      case 3:
        return 'My Bookings';
      case 4:
        return 'Notices & Announcements';
      case 5:
        return 'Complaints & Repairs';
      case 6:
        return 'My Attendance';
      case 7:
        return 'Payments & Dues';
      case 8:
        return 'Mess Management';
      case 9:
        return 'My Profile';
      case 10:
        return 'Notifications';
      case 11:
        return 'Settings';
      default:
        return 'Home';
    }
  }

  String _getTabSubtitle(String firstName) {
    switch (_selectedIndex) {
      case 0:
        return 'Welcome back, $firstName';
      case 1:
        return 'Overview of your assigned room and amenities';
      case 2:
        return 'Browse and book available hostel rooms';
      case 3:
        return 'Track your room booking requests and approvals';
      case 4:
        return 'Stay updated with hostel announcements';
      case 5:
        return 'Raise maintenance issues and track resolution';
      case 6:
        return 'View your daily attendance history and monthly log';
      case 7:
        return 'Pay hostel fees, mess dues, and view receipts';
      case 8:
        return 'Daily mess schedule and meal menus';
      case 9:
        return 'Manage your personal and emergency contacts';
      case 10:
        return 'Important alerts and updates';
      case 11:
        return 'Manage application preferences';
      default:
        return 'Welcome back, $firstName';
    }
  }

  void _showStudentSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: _StudentGlobalSearchDelegate(onNavigate: _navigateToTab),
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;
    final firstName = student?.name.split(' ').first ?? 'Karan';
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.backgroundColor,
          drawer: isDesktop
              ? null
              : Drawer(
                  child: _buildSidebarContent(service, firstName, isDrawer: true),
                ),
          appBar: isDesktop
              ? null
              : AppBar(
                  title: Text(_getTabTitle()),
                  backgroundColor: AppTheme.darkNavyText,
                  actions: [
                    IconButton(
                      icon: const Icon(Icons.search),
                      onPressed: () => _showStudentSearch(context),
                    ),
                    if (student != null)
                      NotificationBadge(service: service, userId: student.id),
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
                    child: _buildSidebarContent(service, firstName, isDrawer: false),
                  ),
                ),

              // 2. Main Area (Compact Top Header + Body)
              Expanded(
                child: Column(
                  children: [
                    if (isDesktop) _buildTopHeader(context, service, firstName, student?.name ?? 'Karan Sharma'),

                    Expanded(
                      child: Container(
                        color: AppTheme.backgroundColor,
                        child: _getScreenWidget(),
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
  Widget _buildTopHeader(BuildContext context, DormService service, String firstName, String fullName) {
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
                _getTabSubtitle(firstName),
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.slateText,
                ),
              ),
            ],
          ),

          // Right: Search, Notifications, Student Profile Avatar
          Row(
            children: [
              InkWell(
                onTap: () => _showStudentSearch(context),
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

              if (service.currentUser != null)
                NotificationBadge(service: service, userId: service.currentUser!.id),

              const SizedBox(width: 16),
              const VerticalDivider(indent: 14, endIndent: 14),
              const SizedBox(width: 12),

              // Student Avatar & Name
              GestureDetector(
                onTap: () => _navigateToTab(9), // Profile
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: AppTheme.primaryBlue,
                      child: Text(
                        firstName.isNotEmpty ? firstName[0].toUpperCase() : 'K',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.darkNavyText,
                          ),
                        ),
                        const Text(
                          'Student',
                          style: TextStyle(fontSize: 10, color: AppTheme.slateText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- Sidebar Content ---
  Widget _buildSidebarContent(DormService service, String firstName, {required bool isDrawer}) {
    return Column(
      children: [
        // Branding Header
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
                    'Student Portal',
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

        // Navigation Items
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
            children: [
              _sidebarNavItem(0, Icons.home_outlined, 'Home', isDrawer),
              _sidebarNavItem(1, Icons.meeting_room_outlined, 'My Room', isDrawer),
              _sidebarNavItem(2, Icons.search_outlined, 'Find a Room', isDrawer),
              _sidebarNavItem(3, Icons.assignment_outlined, 'My Bookings', isDrawer),
              _sidebarNavItem(4, Icons.campaign_outlined, 'Notices', isDrawer),
              _sidebarNavItem(5, Icons.handyman_outlined, 'Complaints', isDrawer),
              _sidebarNavItem(6, Icons.fact_check_outlined, 'Attendance', isDrawer),
              _sidebarNavItem(7, Icons.payments_outlined, 'Payments', isDrawer),
              _sidebarNavItem(8, Icons.restaurant_outlined, 'Mess', isDrawer),
              _sidebarNavItem(9, Icons.person_outline, 'Profile', isDrawer),
              _sidebarNavItem(10, Icons.notifications_none_outlined, 'Notifications', isDrawer),
              _sidebarNavItem(11, Icons.settings_outlined, 'Settings', isDrawer),
            ],
          ),
        ),

        const Divider(color: Color(0xFF334155), height: 1),

        // Logout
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

// --- Global Search Delegate for Student ---
class _StudentGlobalSearchDelegate extends SearchDelegate {
  final Function(int) onNavigate;

  _StudentGlobalSearchDelegate({required this.onNavigate});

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
  Widget buildResults(BuildContext context) => _buildResultsList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildResultsList(context);

  Widget _buildResultsList(BuildContext context) {
    final service = DormService();
    final q = query.trim().toLowerCase();

    if (q.isEmpty) {
      return const Center(child: Text('Type to search available rooms, notices, or complaints...'));
    }

    final matchedRooms = service.rooms.where((r) => r.roomNumber.toLowerCase().contains(q) || r.categoryName.toLowerCase().contains(q)).toList();
    final matchedNotices = service.notices.where((n) => n.title.toLowerCase().contains(q) || n.description.toLowerCase().contains(q)).toList();

    return ListView(
      children: [
        if (matchedRooms.isNotEmpty) ...[
          const ListTile(title: Text('Available Rooms', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
          ...matchedRooms.map((r) => ListTile(
                title: Text('Room ${r.roomNumber} (${r.block})'),
                subtitle: Text('Category: ${r.categoryName} • ₹${r.priceMonthly}/mo'),
                onTap: () {
                  close(context, null);
                  onNavigate(2); // Find a Room Tab
                },
              )),
        ],
        if (matchedNotices.isNotEmpty) ...[
          const ListTile(title: Text('Notices', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue))),
          ...matchedNotices.map((n) => ListTile(
                title: Text(n.title),
                subtitle: Text(n.description),
                onTap: () {
                  close(context, null);
                  onNavigate(4); // Notices Tab
                },
              )),
        ],
      ],
    );
  }
}

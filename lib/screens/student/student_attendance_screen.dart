import 'package:flutter/material.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  State<StudentAttendanceScreen> createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  late String _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = _formatMonthYear(now);
  }

  String _formatMonthYear(DateTime dt) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDateLabel(DateTime dt, DateTime now) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final isToday = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    final yesterday = now.subtract(const Duration(days: 1));
    final isYesterday = dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day;

    if (isToday) {
      return 'Today (${dt.day} ${months[dt.month - 1]} ${dt.year})';
    } else if (isYesterday) {
      return 'Yesterday (${dt.day} ${months[dt.month - 1]} ${dt.year})';
    } else {
      return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
    }
  }

  List<Map<String, dynamic>> _generateAttendanceLogs(DateTime now) {
    final List<Map<String, dynamic>> logs = [];

    for (int i = 0; i < 30; i++) {
      final date = now.subtract(Duration(days: i));
      if (date.isAfter(now)) continue; // Never display future dates

      String status = 'Present';
      Color color = Colors.green;

      if (i == 4 || i == 18) {
        status = 'Leave Approved';
        color = Colors.blue;
      } else if (i == 9 || i == 23) {
        status = 'Absent';
        color = Colors.red;
      }

      logs.add({
        'date': date,
        'label': _formatDateLabel(date, now),
        'status': status,
        'color': color,
      });
    }

    // Sort descending by actual DateTime value (latest to oldest)
    logs.sort((a, b) => (b['date'] as DateTime).compareTo(a['date'] as DateTime));
    return logs;
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final student = DormService().currentUser;
    final attPct = student?.attendancePercentage ?? 92.0;

    final currentMonthStr = _formatMonthYear(now);
    final prevMonth1Str = _formatMonthYear(DateTime(now.year, now.month - 1, 1));
    final prevMonth2Str = _formatMonthYear(DateTime(now.year, now.month - 2, 1));

    final attendanceLogs = _generateAttendanceLogs(now);

    int presentCount = attendanceLogs.where((l) => l['status'] == 'Present').length;
    int absentCount = attendanceLogs.where((l) => l['status'] == 'Absent').length;
    int leaveCount = attendanceLogs.where((l) => l['status'] == 'Leave Approved').length;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Month Selector Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monthly Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                DropdownButton<String>(
                  value: _selectedMonth,
                  items: [
                    DropdownMenuItem(value: currentMonthStr, child: Text(currentMonthStr)),
                    DropdownMenuItem(value: prevMonth1Str, child: Text(prevMonth1Str)),
                    DropdownMenuItem(value: prevMonth2Str, child: Text(prevMonth2Str)),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedMonth = val);
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Main Percentage Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Overall Attendance', style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 4),
                          Text('${attPct.toStringAsFixed(0)}%', style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Icon(Icons.check_circle_outline, color: Colors.white, size: 50),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: attPct / 100.0,
                      minHeight: 8,
                      backgroundColor: Colors.white24,
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Summary Breakdown Chips
            Row(
              children: [
                Expanded(child: _statBox('Present Days', '$presentCount Days', Colors.green)),
                const SizedBox(width: 10),
                Expanded(child: _statBox('Absent Days', '$absentCount Days', Colors.red)),
                const SizedBox(width: 10),
                Expanded(child: _statBox('Leave / Approved', '$leaveCount Days', Colors.blue)),
              ],
            ),
            const SizedBox(height: 24),

            const Text('Daily Attendance History (Latest First)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
            const SizedBox(height: 12),

            Column(
              children: attendanceLogs.map((log) {
                return _attendanceTile(
                  log['label'] as String,
                  log['status'] as String,
                  log['color'] as Color,
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _attendanceTile(String date, String status, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        title: Text(date, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ),
    );
  }
}

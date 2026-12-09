import 'package:flutter/material.dart';
import '../../models/attendance_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class StudentAttendanceScreen extends StatefulWidget {
  const StudentAttendanceScreen({super.key});

  @override
  State<StudentAttendanceScreen> createState() => _StudentAttendanceScreenState();
}

class _StudentAttendanceScreenState extends State<StudentAttendanceScreen> {
  DateTime _calendarMonth = DateTime.now();
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    DormService().loadAttendanceFromFirebase();
  }

  String _formatDateKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  String _formatMonthYear(DateTime dt) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  String _formatDisplayDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} (${weekdays[dt.weekday - 1]})';
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final student = service.currentUser;
    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final myRecords = service.attendanceRecords
            .where((r) => r.studentId == student?.id)
            .toList();

        // Sort descending (latest first)
        myRecords.sort((a, b) => b.date.compareTo(a.date));

        // Filter out future dates
        final now = DateTime.now();
        final validRecords = myRecords.where((r) => !r.date.isAfter(now)).toList();

        final dateMap = <String, AttendanceRecord>{};
        for (var r in validRecords) {
          dateMap[_formatDateKey(r.date)] = r;
        }

        final calculatedPct = service.calculateStudentAttendancePercentage(student?.id ?? '');
        int presentDays = validRecords.where((r) => r.status == AttendanceStatus.present).length;
        int absentDays = validRecords.where((r) => r.status == AttendanceStatus.absent).length;
        int leaveDays = validRecords.where((r) => r.status == AttendanceStatus.onLeave).length;

        final selectedKey = _formatDateKey(_selectedDate);
        final selectedRecord = dateMap[selectedKey];

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Student Info & Overall Attendance Banner
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue,
                      borderRadius: BorderRadius.circular(16),
                    ),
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
                                  student?.name ?? 'Karan Sharma',
                                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                Text(
                                  'ID: ${student?.rollNumber ?? 'DE-2026-104'} • Room ${student?.roomNumber ?? '302'} (${student?.block ?? 'Block B'})',
                                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Overall Attendance', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                Text(
                                  calculatedPct == null ? 'No Records Yet' : '${calculatedPct.toStringAsFixed(0)}%',
                                  style: TextStyle(color: Colors.white, fontSize: calculatedPct == null ? 18 : 32, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        if (calculatedPct != null) ...[
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: calculatedPct / 100.0,
                              minHeight: 8,
                              backgroundColor: Colors.white24,
                              valueColor: const AlwaysStoppedAnimation<Color>(Colors.greenAccent),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. MAIN SPLIT (65% Attendance History / 35% Calendar & Stats)
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 65,
                        child: _buildAttendanceHistoryCard(validRecords),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 35,
                        child: Column(
                          children: [
                            _buildCalendarCard(dateMap, selectedRecord),
                            const SizedBox(height: 16),
                            _buildSummaryBreakdown(presentDays, absentDays, leaveDays),
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  _buildSummaryBreakdown(presentDays, absentDays, leaveDays),
                  const SizedBox(height: 16),
                  _buildCalendarCard(dateMap, selectedRecord),
                  const SizedBox(height: 16),
                  _buildAttendanceHistoryCard(validRecords),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Attendance History List Card ---
  Widget _buildAttendanceHistoryCard(List<AttendanceRecord> records) {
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
                Icon(Icons.history_outlined, color: AppTheme.primaryBlue, size: 22),
                SizedBox(width: 8),
                Text('Daily Attendance History (Latest First)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            records.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(child: Text('No attendance records logged yet.', style: TextStyle(color: AppTheme.slateText))),
                  )
                : Column(
                    children: records.map((rec) {
                      final statusBadge = StatusBadge.forStatus(
                        rec.status == AttendanceStatus.present
                            ? 'PRESENT'
                            : rec.status == AttendanceStatus.absent
                                ? 'ABSENT'
                                : 'ON LEAVE',
                      );

                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          title: Text(_formatDisplayDate(rec.date), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (rec.checkInTime != null) Text('Check-in: ${rec.checkInTime}', style: const TextStyle(fontSize: 12, color: AppTheme.slateText)),
                              if (rec.note != null && rec.note!.isNotEmpty)
                                Text('Note: ${rec.note}', style: const TextStyle(fontSize: 12, color: AppTheme.primaryBlue, fontWeight: FontWeight.w500)),
                            ],
                          ),
                          trailing: statusBadge,
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  // --- Right-Side Interactive Calendar Card ---
  Widget _buildCalendarCard(Map<String, AttendanceRecord> dateMap, AttendanceRecord? selectedRecord) {
    final year = _calendarMonth.year;
    final month = _calendarMonth.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startingWeekday = firstDayOfMonth.weekday % 7;
    final now = DateTime.now();

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.cardBorderColor, width: 0.8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatMonthYear(_calendarMonth),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 20),
                      onPressed: () {
                        setState(() {
                          _calendarMonth = DateTime(year, month - 1, 1);
                        });
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 20),
                      onPressed: () {
                        setState(() {
                          _calendarMonth = DateTime(year, month + 1, 1);
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: const [
                Text('Sun', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Mon', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Tue', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Wed', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Thu', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Fri', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                Text('Sat', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.slateText)),
              ],
            ),
            const SizedBox(height: 8),

            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: startingWeekday + daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
              ),
              itemBuilder: (context, index) {
                if (index < startingWeekday) {
                  return const SizedBox();
                }

                final day = index - startingWeekday + 1;
                final date = DateTime(year, month, day);
                final key = _formatDateKey(date);
                final record = dateMap[key];

                final isSelected = _selectedDate.year == year && _selectedDate.month == month && _selectedDate.day == day;
                final isToday = now.year == year && now.month == month && now.day == day;

                Color? badgeColor;
                if (record != null) {
                  if (record.status == AttendanceStatus.present) badgeColor = Colors.green;
                  if (record.status == AttendanceStatus.absent) badgeColor = Colors.red;
                  if (record.status == AttendanceStatus.onLeave) badgeColor = Colors.orange;
                }

                return InkWell(
                  onTap: () {
                    setState(() {
                      _selectedDate = date;
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : (badgeColor != null ? badgeColor.withValues(alpha: 0.15) : (isToday ? Colors.blue.shade50 : Colors.transparent)),
                      borderRadius: BorderRadius.circular(8),
                      border: isSelected
                          ? Border.all(color: AppTheme.primaryBlue, width: 2)
                          : badgeColor != null
                              ? Border.all(color: badgeColor, width: 1.5)
                              : isToday
                                  ? Border.all(color: AppTheme.primaryBlue)
                                  : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$day',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                            color: isSelected
                                ? Colors.white
                                : badgeColor ?? (isToday ? AppTheme.primaryBlue : AppTheme.darkNavyText),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            const Divider(),

            // Selected Date Details Card
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Selected Date: ${_formatDisplayDate(_selectedDate)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryBlue)),
                  const SizedBox(height: 4),
                  if (selectedRecord != null) ...[
                    Row(
                      children: [
                        const Text('Status: ', style: TextStyle(fontSize: 12, color: AppTheme.slateText)),
                        StatusBadge.forStatus(
                          selectedRecord.status == AttendanceStatus.present
                              ? 'PRESENT'
                              : selectedRecord.status == AttendanceStatus.absent
                                  ? 'ABSENT'
                                  : 'ON LEAVE',
                        ),
                      ],
                    ),
                    if (selectedRecord.note != null) ...[
                      const SizedBox(height: 4),
                      Text('Note: ${selectedRecord.note}', style: const TextStyle(fontSize: 11, color: AppTheme.slateText)),
                    ],
                  ] else ...[
                    const Text('No attendance recorded for this date.', style: TextStyle(fontSize: 12, color: AppTheme.slateText)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Summary Breakdown Chips ---
  Widget _buildSummaryBreakdown(int present, int absent, int leave) {
    return Column(
      children: [
        _statBox('Total Present Days', '$present Days', Colors.green, Colors.green.shade50),
        const SizedBox(height: 8),
        _statBox('Total Absent Days', '$absent Days', Colors.red, Colors.red.shade50),
        const SizedBox(height: 8),
        _statBox('Total Leave / Approved', '$leave Days', Colors.orange, Colors.orange.shade50),
      ],
    );
  }

  Widget _statBox(String label, String value, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color)),
          Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}

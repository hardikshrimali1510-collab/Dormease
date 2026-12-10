import 'package:flutter/material.dart';
import '../../models/attendance_model.dart';
import '../../models/user_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/status_badge.dart';

class AdminAttendanceScreen extends StatefulWidget {
  const AdminAttendanceScreen({super.key});

  @override
  State<AdminAttendanceScreen> createState() => _AdminAttendanceScreenState();
}

class _AdminAttendanceScreenState extends State<AdminAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _calendarMonth = DateTime.now();
  String _searchQuery = '';
  String? _selectedBlock;
  String? _selectedRoom;

  @override
  void initState() {
    super.initState();
    DormService().loadAttendanceFromFirebase();
  }

  String _formatDateKey(DateTime dt) {
    return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
  }

  String _formatDisplayDate(DateTime dt) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  String _formatMonthYear(DateTime dt) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${months[dt.month - 1]} ${dt.year}';
  }

  Future<void> _quickUpdateStatus(UserModel student, AttendanceStatus status, AttendanceRecord? existingRecord) async {
    final dateKey = _formatDateKey(_selectedDate);
    final docId = '${student.id}_$dateKey';

    final record = AttendanceRecord(
      id: docId,
      studentId: student.id,
      studentName: student.name,
      roomNumber: student.roomNumber ?? 'Unassigned',
      block: student.block ?? 'Block A',
      date: _selectedDate,
      status: status,
      checkInTime: existingRecord?.checkInTime ?? (status == AttendanceStatus.present ? '08:30 AM' : null),
      note: existingRecord?.note,
    );

    try {
      await DormService().saveAttendanceRecord(record);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${student.name} marked ${record.statusText}'),
          backgroundColor: status == AttendanceStatus.present ? Colors.green : (status == AttendanceStatus.absent ? Colors.red : Colors.orange),
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void _showMarkAttendanceDialog(BuildContext context, UserModel student, AttendanceRecord? existingRecord) {
    AttendanceStatus status = existingRecord?.status ?? AttendanceStatus.present;
    final checkInController = TextEditingController(text: existingRecord?.checkInTime ?? '08:30 AM');
    final noteController = TextEditingController(text: existingRecord?.note ?? '');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              title: Row(
                children: [
                  const Icon(Icons.fact_check_outlined, color: AppTheme.primaryBlue),
                  const SizedBox(width: 8),
                  Text('Mark Attendance: ${student.name}'),
                ],
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Date: ${_formatDisplayDate(_selectedDate)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.slateText)),
                    Text('Room: ${student.roomNumber ?? 'Unassigned'} (${student.block ?? 'Block A'})', style: const TextStyle(color: AppTheme.slateText)),
                    const SizedBox(height: 16),

                    const Text('Attendance Status *', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),

                    SegmentedButton<AttendanceStatus>(
                      segments: const [
                        ButtonSegment(value: AttendanceStatus.present, label: Text('Present'), icon: Icon(Icons.check_circle_outline, color: Colors.green)),
                        ButtonSegment(value: AttendanceStatus.absent, label: Text('Absent'), icon: Icon(Icons.cancel_outlined, color: Colors.red)),
                        ButtonSegment(value: AttendanceStatus.onLeave, label: Text('Leave'), icon: Icon(Icons.event_busy, color: Colors.orange)),
                      ],
                      selected: {status},
                      onSelectionChanged: (val) {
                        setModalState(() => status = val.first);
                      },
                    ),
                    const SizedBox(height: 16),

                    if (status == AttendanceStatus.present) ...[
                      TextFormField(
                        controller: checkInController,
                        decoration: const InputDecoration(
                          labelText: 'Check-in Time',
                          prefixIcon: Icon(Icons.access_time),
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],

                    TextFormField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Admin Notes / Remarks',
                        hintText: 'e.g. Approved medical leave',
                        prefixIcon: Icon(Icons.notes),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  onPressed: () async {
                    final dateKey = _formatDateKey(_selectedDate);
                    final docId = '${student.id}_$dateKey';

                    final record = AttendanceRecord(
                      id: docId,
                      studentId: student.id,
                      studentName: student.name,
                      roomNumber: student.roomNumber ?? 'Unassigned',
                      block: student.block ?? 'Block A',
                      date: _selectedDate,
                      status: status,
                      checkInTime: status == AttendanceStatus.present ? checkInController.text.trim() : null,
                      note: noteController.text.trim().isNotEmpty ? noteController.text.trim() : null,
                    );

                    try {
                      await DormService().saveAttendanceRecord(record);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Attendance updated for ${student.name}'), backgroundColor: Colors.green),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error saving attendance: $e'), backgroundColor: Colors.red),
                      );
                    }
                  },
                  child: const Text('Save Record'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();
    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final students = service.users.where((u) => u.role == UserRole.student).toList();
        final dateKey = _formatDateKey(_selectedDate);

        // Map date records
        final dateRecordsMap = <String, AttendanceRecord>{};
        for (var rec in service.attendanceRecords) {
          if (_formatDateKey(rec.date) == dateKey) {
            dateRecordsMap[rec.studentId] = rec;
          }
        }

        // Filtered students
        final filteredStudents = students.where((st) {
          final q = _searchQuery.toLowerCase();
          final matchesSearch = q.isEmpty ||
              st.name.toLowerCase().contains(q) ||
              st.id.toLowerCase().contains(q) ||
              (st.rollNumber?.toLowerCase().contains(q) ?? false) ||
              (st.roomNumber?.toLowerCase().contains(q) ?? false);

          final matchesBlock = _selectedBlock == null || st.block == _selectedBlock;
          final matchesRoom = _selectedRoom == null || st.roomNumber == _selectedRoom;

          return matchesSearch && matchesBlock && matchesRoom;
        }).toList();

        // Calculate Summary Counts for Selected Date
        final totalStudents = students.length;
        int presentCount = 0;
        int absentCount = 0;
        int leaveCount = 0;

        for (var st in students) {
          final rec = dateRecordsMap[st.id];
          if (rec != null) {
            if (rec.status == AttendanceStatus.present) presentCount++;
            if (rec.status == AttendanceStatus.absent) absentCount++;
            if (rec.status == AttendanceStatus.onLeave) leaveCount++;
          }
        }

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. TOP HEADER & FILTERS PANEL
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Attendance Management',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                            ),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.calendar_today, size: 18),
                              label: Text(_formatDisplayDate(_selectedDate)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.primaryBlue),
                              ),
                              onPressed: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime(2025),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setState(() {
                                    _selectedDate = picked;
                                    _calendarMonth = picked;
                                  });
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        // Filters Row
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            SizedBox(
                              width: 260,
                              child: TextField(
                                decoration: const InputDecoration(
                                  hintText: 'Search student name, ID, or room...',
                                  prefixIcon: Icon(Icons.search, size: 20),
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                              ),
                            ),
                            DropdownButton<String?>(
                              value: _selectedBlock,
                              hint: const Text('Block: All'),
                              items: const [
                                DropdownMenuItem(value: null, child: Text('All Blocks')),
                                DropdownMenuItem(value: 'Block A', child: Text('Block A')),
                                DropdownMenuItem(value: 'Block B', child: Text('Block B')),
                                DropdownMenuItem(value: 'Block C', child: Text('Block C')),
                              ],
                              onChanged: (val) => setState(() => _selectedBlock = val),
                            ),
                            DropdownButton<String?>(
                              value: _selectedRoom,
                              hint: const Text('Room: All'),
                              items: [
                                const DropdownMenuItem(value: null, child: Text('All Rooms')),
                                ...service.rooms.map((r) => DropdownMenuItem(value: r.roomNumber, child: Text('Room ${r.roomNumber}'))),
                              ],
                              onChanged: (val) => setState(() => _selectedRoom = val),
                            ),
                            if (_searchQuery.isNotEmpty || _selectedBlock != null || _selectedRoom != null)
                              TextButton.icon(
                                icon: const Icon(Icons.clear, size: 16),
                                label: const Text('Clear Filters'),
                                onPressed: () {
                                  setState(() {
                                    _searchQuery = '';
                                    _selectedBlock = null;
                                    _selectedRoom = null;
                                  });
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // 2. MAIN SPLIT (65% Table / 35% Calendar & Summary Cards)
                if (isDesktop)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 65,
                        child: _buildAttendanceTableCard(context, filteredStudents, dateRecordsMap),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        flex: 35,
                        child: Column(
                          children: [
                            _buildCalendarCard(),
                            const SizedBox(height: 16),
                            _buildSummaryCards(totalStudents, presentCount, absentCount, leaveCount),
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  _buildSummaryCards(totalStudents, presentCount, absentCount, leaveCount),
                  const SizedBox(height: 16),
                  _buildCalendarCard(),
                  const SizedBox(height: 16),
                  _buildAttendanceTableCard(context, filteredStudents, dateRecordsMap),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Attendance Table Card ---
  Widget _buildAttendanceTableCard(
    BuildContext context,
    List<UserModel> studentList,
    Map<String, AttendanceRecord> dateRecordsMap,
  ) {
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
                  'Student Attendance Logs (${_formatDisplayDate(_selectedDate)})',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText),
                ),
                Text(
                  '${studentList.length} Students',
                  style: const TextStyle(fontSize: 12, color: AppTheme.slateText),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(),

            studentList.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No attendance records found for this selection.', style: TextStyle(color: AppTheme.slateText)),
                    ),
                  )
                : SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width >= 1000
                          ? MediaQuery.of(context).size.width * 0.58
                          : 800,
                      child: DataTable(
                        columnSpacing: 14,
                        columns: const [
                          DataColumn(label: Text('Student ID', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Student Name', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Room ID', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Attendance %', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                          DataColumn(label: Text('Quick Action / Notes', style: TextStyle(fontWeight: FontWeight.bold))),
                        ],
                        rows: studentList.map((st) {
                          final rec = dateRecordsMap[st.id];
                          final pct = DormService().calculateStudentAttendancePercentage(st.id);
                          final pctText = pct == null ? 'N/A' : '${pct.toStringAsFixed(0)}%';
                          final statusText = rec?.statusText ?? 'Not Marked';
                          final statusBadge = StatusBadge.forStatus(
                            statusText == 'Present'
                                ? 'PRESENT'
                                : statusText == 'Absent'
                                    ? 'ABSENT'
                                    : statusText == 'Leave'
                                        ? 'ON LEAVE'
                                        : 'NOT MARKED',
                          );

                          return DataRow(
                            cells: [
                              DataCell(Text(st.rollNumber ?? st.id.substring(0, 6), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12))),
                              DataCell(Text(st.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))),
                              DataCell(Text('Room ${st.roomNumber ?? '302'}', style: const TextStyle(fontSize: 13))),
                              DataCell(Text(pctText, style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryBlue, fontSize: 12))),
                              DataCell(statusBadge),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    InkWell(
                                      onTap: () => _quickUpdateStatus(st, AttendanceStatus.present, rec),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: rec?.status == AttendanceStatus.present ? Colors.green : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: rec?.status == AttendanceStatus.present ? Colors.green : Colors.grey.shade300),
                                        ),
                                        child: Text('Present', style: TextStyle(color: rec?.status == AttendanceStatus.present ? Colors.white : Colors.grey.shade800, fontWeight: FontWeight.bold, fontSize: 11)),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () => _quickUpdateStatus(st, AttendanceStatus.absent, rec),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: rec?.status == AttendanceStatus.absent ? Colors.red : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: rec?.status == AttendanceStatus.absent ? Colors.red : Colors.grey.shade300),
                                        ),
                                        child: Text('Absent', style: TextStyle(color: rec?.status == AttendanceStatus.absent ? Colors.white : Colors.grey.shade800, fontWeight: FontWeight.bold, fontSize: 11)),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    InkWell(
                                      onTap: () => _quickUpdateStatus(st, AttendanceStatus.onLeave, rec),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: rec?.status == AttendanceStatus.onLeave ? Colors.orange : Colors.grey.shade100,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: rec?.status == AttendanceStatus.onLeave ? Colors.orange : Colors.grey.shade300),
                                        ),
                                        child: Text('Leave', style: TextStyle(color: rec?.status == AttendanceStatus.onLeave ? Colors.white : Colors.grey.shade800, fontWeight: FontWeight.bold, fontSize: 11)),
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(Icons.edit_note, size: 20, color: AppTheme.primaryBlue),
                                      tooltip: 'Add Notes & Check-in',
                                      onPressed: () => _showMarkAttendanceDialog(context, st, rec),
                                    ),
                                  ],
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

  // --- Right-Side Calendar Card ---
  Widget _buildCalendarCard() {
    final year = _calendarMonth.year;
    final month = _calendarMonth.month;

    final firstDayOfMonth = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final startingWeekday = firstDayOfMonth.weekday % 7; // 0 for Sunday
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
          children: [
            // Calendar Header with Navigation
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

            // Weekday Labels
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

            // Calendar Days Grid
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
                final isSelected = _selectedDate.year == year && _selectedDate.month == month && _selectedDate.day == day;
                final isToday = now.year == year && now.month == month && now.day == day;
                final isFuture = date.isAfter(DateTime(now.year, now.month, now.day));

                return InkWell(
                  onTap: isFuture
                      ? null
                      : () {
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
                          : isToday
                              ? Colors.blue.shade50
                              : Colors.transparent,
                      borderRadius: BorderRadius.circular(8),
                      border: isToday && !isSelected ? Border.all(color: AppTheme.primaryBlue) : null,
                    ),
                    child: Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected || isToday ? FontWeight.bold : FontWeight.normal,
                        color: isFuture
                            ? Colors.grey.shade400
                            : isSelected
                                ? Colors.white
                                : isToday
                                    ? AppTheme.primaryBlue
                                    : AppTheme.darkNavyText,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  // --- Summary Cards ---
  Widget _buildSummaryCards(int total, int present, int absent, int leave) {
    return Column(
      children: [
        _summaryCard('Total Active Students', '$total', Icons.school, Colors.amber.shade700, Colors.amber.shade50),
        const SizedBox(height: 8),
        _summaryCard('Present Today', '$present', Icons.check_circle_outline, Colors.green.shade700, Colors.green.shade50),
        const SizedBox(height: 8),
        _summaryCard('Absent Today', '$absent', Icons.cancel_outlined, Colors.red.shade700, Colors.red.shade50),
        const SizedBox(height: 8),
        _summaryCard('On Leave Today', '$leave', Icons.event_busy, Colors.orange.shade800, Colors.orange.shade50),
      ],
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color, Color bgColor) {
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
          Row(
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(width: 10),
              Text(
                title,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: color),
              ),
            ],
          ),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
          ),
        ],
      ),
    );
  }
}

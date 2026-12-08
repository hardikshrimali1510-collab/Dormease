enum AttendanceStatus { present, absent, onLeave }

class AttendanceRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final DateTime date;
  AttendanceStatus status;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    required this.date,
    required this.status,
  });
}

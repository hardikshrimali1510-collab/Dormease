enum AttendanceStatus { present, absent, onLeave }

class AttendanceRecord {
  final String id;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final String block;
  final DateTime date;
  final String? checkInTime;
  final String? note;
  AttendanceStatus status;

  AttendanceRecord({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    this.block = 'Block A',
    required this.date,
    this.checkInTime,
    this.note,
    required this.status,
  });

  String get statusText {
    switch (status) {
      case AttendanceStatus.present:
        return 'Present';
      case AttendanceStatus.absent:
        return 'Absent';
      case AttendanceStatus.onLeave:
        return 'Leave';
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'studentId': studentId,
      'studentName': studentName,
      'roomNumber': roomNumber,
      'block': block,
      'date': date.toIso8601String(),
      'checkInTime': checkInTime,
      'note': note,
      'status': status.name,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json, String docId) {
    return AttendanceRecord(
      id: docId,
      studentId: json['studentId'] as String? ?? '',
      studentName: json['studentName'] as String? ?? 'Student',
      roomNumber: json['roomNumber'] as String? ?? 'Unassigned',
      block: json['block'] as String? ?? 'Block A',
      date: json['date'] != null ? DateTime.tryParse(json['date'] as String) ?? DateTime.now() : DateTime.now(),
      checkInTime: json['checkInTime'] as String?,
      note: json['note'] as String?,
      status: AttendanceStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => AttendanceStatus.present,
      ),
    );
  }
}

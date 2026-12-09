enum VisitorStatus { pending, approved, rejected, checkedIn, checkedOut }

class VisitorModel {
  final String id;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final String visitorName;
  final String phone;
  final String relation;
  final DateTime visitDate;
  final String visitTime;
  final String purpose;
  VisitorStatus status;

  VisitorModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    required this.visitorName,
    required this.phone,
    required this.relation,
    required this.visitDate,
    required this.visitTime,
    required this.purpose,
    this.status = VisitorStatus.pending,
  });

  String get statusText {
    switch (status) {
      case VisitorStatus.pending:
        return 'Pending Approval';
      case VisitorStatus.approved:
        return 'Approved';
      case VisitorStatus.rejected:
        return 'Rejected';
      case VisitorStatus.checkedIn:
        return 'Checked In';
      case VisitorStatus.checkedOut:
        return 'Checked Out';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'studentId': studentId,
        'studentName': studentName,
        'roomNumber': roomNumber,
        'visitorName': visitorName,
        'phone': phone,
        'relation': relation,
        'visitDate': visitDate.toIso8601String(),
        'visitTime': visitTime,
        'purpose': purpose,
        'status': status.name,
      };

  factory VisitorModel.fromJson(Map<String, dynamic> json, String docId) => VisitorModel(
        id: docId,
        studentId: json['studentId'] as String? ?? '',
        studentName: json['studentName'] as String? ?? 'Student',
        roomNumber: json['roomNumber'] as String? ?? 'Unassigned',
        visitorName: json['visitorName'] as String? ?? 'Visitor',
        phone: json['phone'] as String? ?? '+91 9876500000',
        relation: json['relation'] as String? ?? 'Parent',
        visitDate: json['visitDate'] != null ? DateTime.tryParse(json['visitDate'] as String) ?? DateTime.now() : DateTime.now(),
        visitTime: json['visitTime'] as String? ?? '10:00 AM',
        purpose: json['purpose'] as String? ?? 'Personal Visit',
        status: VisitorStatus.values.firstWhere(
          (e) => e.name == json['status'],
          orElse: () => VisitorStatus.pending,
        ),
      );
}

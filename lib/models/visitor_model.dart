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
}

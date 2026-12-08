enum ComplaintCategory { electrical, plumbing, wifi, furniture, cleaning, ac, bathroom, other }

enum ComplaintStatus { submitted, assigned, inProgress, resolved, closed }

class ComplaintModel {
  final String id;
  final String studentId;
  final String studentName;
  final String roomNumber;
  final ComplaintCategory category;
  final String title;
  final String description;
  final String priority; // 'Low', 'Medium', 'High', 'Urgent'
  ComplaintStatus status;
  String? assignedStaff;
  String? adminResponse;
  final DateTime createdAt;

  ComplaintModel({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.roomNumber,
    required this.category,
    required this.title,
    required this.description,
    this.priority = 'Medium',
    this.status = ComplaintStatus.submitted,
    this.assignedStaff,
    this.adminResponse,
    required this.createdAt,
  });

  String get categoryName {
    switch (category) {
      case ComplaintCategory.electrical:
        return 'Electrical';
      case ComplaintCategory.plumbing:
        return 'Plumbing';
      case ComplaintCategory.wifi:
        return 'WiFi / Internet';
      case ComplaintCategory.furniture:
        return 'Furniture';
      case ComplaintCategory.cleaning:
        return 'Cleaning';
      case ComplaintCategory.ac:
        return 'AC / Ventilation';
      case ComplaintCategory.bathroom:
        return 'Bathroom';
      case ComplaintCategory.other:
        return 'Other';
    }
  }

  String get statusText {
    switch (status) {
      case ComplaintStatus.submitted:
        return 'Submitted';
      case ComplaintStatus.assigned:
        return 'Assigned';
      case ComplaintStatus.inProgress:
        return 'In Progress';
      case ComplaintStatus.resolved:
        return 'Resolved';
      case ComplaintStatus.closed:
        return 'Closed';
    }
  }
}

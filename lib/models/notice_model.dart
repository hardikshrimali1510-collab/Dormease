enum NoticeCategory { general, academic, hostelRules, maintenance, emergency, mess, holiday }

class NoticeModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String priority; // 'High', 'Medium', 'Low'
  final NoticeCategory category;
  final bool isImportant;
  final String postedBy;

  NoticeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.priority = 'Medium',
    this.category = NoticeCategory.general,
    this.isImportant = false,
    this.postedBy = 'Chief Warden',
  });

  String get categoryName {
    switch (category) {
      case NoticeCategory.general:
        return 'General';
      case NoticeCategory.academic:
        return 'Academic';
      case NoticeCategory.hostelRules:
        return 'Hostel Rules';
      case NoticeCategory.maintenance:
        return 'Maintenance';
      case NoticeCategory.emergency:
        return 'Emergency';
      case NoticeCategory.mess:
        return 'Mess';
      case NoticeCategory.holiday:
        return 'Holiday';
    }
  }
}

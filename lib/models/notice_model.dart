enum NoticeCategory { general, academic, hostelRules, maintenance, emergency, mess, holiday, fees, events }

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
      case NoticeCategory.fees:
        return 'Fees';
      case NoticeCategory.events:
        return 'Events';
    }
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'date': date.toIso8601String(),
        'priority': priority,
        'category': category.name,
        'isImportant': isImportant,
        'postedBy': postedBy,
      };

  factory NoticeModel.fromJson(Map<String, dynamic> json, String docId) => NoticeModel(
        id: docId,
        title: json['title'] as String? ?? '',
        description: json['description'] as String? ?? '',
        date: json['date'] != null ? DateTime.tryParse(json['date'] as String) ?? DateTime.now() : DateTime.now(),
        priority: json['priority'] as String? ?? 'Medium',
        category: NoticeCategory.values.firstWhere(
          (e) => e.name == json['category'],
          orElse: () => NoticeCategory.general,
        ),
        isImportant: json['isImportant'] as bool? ?? false,
        postedBy: json['postedBy'] as String? ?? 'Chief Warden',
      );
}

import 'package:flutter/material.dart';
import '../../models/notice_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class NoticesScreen extends StatefulWidget {
  const NoticesScreen({super.key});

  @override
  State<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends State<NoticesScreen> {
  NoticeCategory? _selectedCat;

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final filteredNotices = service.notices.where((n) {
          if (_selectedCat != null && n.category != _selectedCat) return false;
          return true;
        }).toList();

        return Scaffold(
          body: Column(
            children: [
              // Category filter bar
              Container(
                color: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      FilterChip(
                        label: const Text('All Notices'),
                        selected: _selectedCat == null,
                        onSelected: (_) => setState(() => _selectedCat = null),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Maintenance'),
                        selected: _selectedCat == NoticeCategory.maintenance,
                        onSelected: (_) => setState(() => _selectedCat = NoticeCategory.maintenance),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Mess'),
                        selected: _selectedCat == NoticeCategory.mess,
                        onSelected: (_) => setState(() => _selectedCat = NoticeCategory.mess),
                      ),
                      const SizedBox(width: 8),
                      FilterChip(
                        label: const Text('Hostel Rules'),
                        selected: _selectedCat == NoticeCategory.hostelRules,
                        onSelected: (_) => setState(() => _selectedCat = NoticeCategory.hostelRules),
                      ),
                    ],
                  ),
                ),
              ),

              // Notices List
              Expanded(
                child: filteredNotices.isEmpty
                    ? const Center(
                        child: Text(
                          'No notices available in this category.',
                          style: TextStyle(color: AppTheme.slateText),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredNotices.length,
                        itemBuilder: (context, index) {
                          final n = filteredNotices[index];

                          // Fallback check to prevent undefined content!
                          final titleStr = n.title.isNotEmpty ? n.title : 'Hostel Notice';
                          final descStr = n.description.isNotEmpty ? n.description : 'No description provided.';

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          titleStr,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                            color: AppTheme.darkNavyText,
                                          ),
                                        ),
                                      ),
                                      if (n.isImportant)
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                          decoration: BoxDecoration(
                                            color: Colors.red.shade50,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: const Text(
                                            'IMPORTANT',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontSize: 10,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    descStr,
                                    style: const TextStyle(color: AppTheme.slateText, height: 1.4),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Posted by ${n.postedBy}',
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                      Text(
                                        '${n.date.day}/${n.date.month}/${n.date.year}',
                                        style: const TextStyle(fontSize: 11, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

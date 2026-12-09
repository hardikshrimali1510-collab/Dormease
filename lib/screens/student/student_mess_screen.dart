import 'package:flutter/material.dart';
import '../../models/mess_model.dart';
import '../../services/dorm_service.dart';
import '../../theme/app_theme.dart';

class StudentMessScreen extends StatefulWidget {
  const StudentMessScreen({super.key});

  @override
  State<StudentMessScreen> createState() => _StudentMessScreenState();
}

class _StudentMessScreenState extends State<StudentMessScreen> {
  String _selectedMeal = 'Lunch';
  int _rating = 5;
  final _feedbackController = TextEditingController();

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  String _getTodayName() {
    const days = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return days[DateTime.now().weekday - 1];
  }

  String _formatTodayDate() {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    final dt = DateTime.now();
    return '${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  void _submitMealFeedback() {
    if (_feedbackController.text.trim().isNotEmpty) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Text('Feedback Submitted'),
            ],
          ),
          content: Text('Thank you for reviewing today\'s $_selectedMeal! Your feedback helps us improve mess quality.'),
          actions: [
            ElevatedButton(
              onPressed: () {
                _feedbackController.clear();
                Navigator.pop(context);
              },
              child: const Text('OK'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a brief feedback comment.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = DormService();

    return ListenableBuilder(
      listenable: service,
      builder: (context, _) {
        final mess = service.messData;
        final todayName = _getTodayName();
        final todayMenu = mess.getTodayMenu();

        return Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Mess Dues Summary Banner
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Monthly Mess Subscription', style: TextStyle(color: Colors.white70)),
                          SizedBox(height: 4),
                          Text('₹3,500 / month', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '100% Pure Veg',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. TODAY'S MESS MENU FIRST
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "TODAY'S MENU ($todayName, ${_formatTodayDate()})",
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primaryBlue),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text('TODAY', style: TextStyle(color: Colors.amber.shade900, fontWeight: FontWeight.bold, fontSize: 11)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                _mealCard('Breakfast', '07:00 AM - 09:15 AM', todayMenu.breakfast, Icons.wb_sunny_outlined, Colors.orange),
                _mealCard('Lunch', '12:00 PM - 02:15 PM', todayMenu.lunch, Icons.wb_sunny, Colors.amber.shade800),
                _mealCard('Dinner', '08:00 PM - 10:15 PM', todayMenu.dinner, Icons.nights_stay_outlined, Colors.indigo),

                const SizedBox(height: 28),

                // 3. FULL WEEKLY MENU TABLE / CARDS
                const Text('Full Weekly Mess Schedule', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                const SizedBox(height: 12),

                ...const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'].map((day) {
                  final menuForDay = mess.getMenuForDay(day);
                  final isCurrentDay = day == todayName;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(
                        color: isCurrentDay ? AppTheme.primaryBlue : AppTheme.cardBorderColor,
                        width: isCurrentDay ? 2 : 1,
                      ),
                    ),
                    color: isCurrentDay ? Colors.blue.shade50.withValues(alpha: 0.5) : Colors.white,
                    child: ExpansionTile(
                      initiallyExpanded: isCurrentDay,
                      leading: Icon(
                        Icons.calendar_today,
                        color: isCurrentDay ? AppTheme.primaryBlue : AppTheme.slateText,
                        size: 20,
                      ),
                      title: Text(
                        day + (isCurrentDay ? ' (Today)' : ''),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isCurrentDay ? AppTheme.primaryBlue : AppTheme.darkNavyText,
                          fontSize: 15,
                        ),
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _menuRow('Breakfast (7:00 AM - 9:15 AM)', menuForDay.breakfast, Colors.orange),
                              const SizedBox(height: 6),
                              _menuRow('Lunch (12:00 PM - 2:15 PM)', menuForDay.lunch, Colors.amber.shade800),
                              const SizedBox(height: 6),
                              _menuRow('Dinner (8:00 PM - 10:15 PM)', menuForDay.dinner, Colors.indigo),
                              const SizedBox(height: 8),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),

                const SizedBox(height: 24),

                // 4. Meal Feedback Form Card
                Card(
                  elevation: 1,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.rate_review_outlined, color: AppTheme.primaryBlue, size: 22),
                            SizedBox(width: 8),
                            Text('Submit Meal Feedback', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
                          ],
                        ),
                        const SizedBox(height: 14),

                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                initialValue: _selectedMeal,
                                decoration: const InputDecoration(labelText: 'Select Meal'),
                                items: const [
                                  DropdownMenuItem(value: 'Breakfast', child: Text('Breakfast')),
                                  DropdownMenuItem(value: 'Lunch', child: Text('Lunch')),
                                  DropdownMenuItem(value: 'Dinner', child: Text('Dinner')),
                                ],
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedMeal = val);
                                },
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Rating', style: TextStyle(fontSize: 12, color: AppTheme.slateText)),
                                Row(
                                  children: List.generate(5, (index) {
                                    return GestureDetector(
                                      onTap: () => setState(() => _rating = index + 1),
                                      child: Icon(
                                        index < _rating ? Icons.star : Icons.star_border,
                                        color: Colors.amber,
                                        size: 22,
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        TextField(
                          controller: _feedbackController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Feedback / Suggestions',
                            hintText: 'e.g., Delicious meals served today!',
                          ),
                        ),
                        const SizedBox(height: 16),

                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.send_rounded, size: 18),
                            label: const Text('Submit Feedback'),
                            onPressed: _submitMealFeedback,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _mealCard(String title, String time, String menuText, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text(time, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(menuText, style: const TextStyle(color: AppTheme.slateText, fontSize: 13)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuRow(String title, String items, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.circle, size: 8, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: color)),
              Text(items, style: const TextStyle(fontSize: 13, color: AppTheme.slateText)),
            ],
          ),
        ),
      ],
    );
  }
}

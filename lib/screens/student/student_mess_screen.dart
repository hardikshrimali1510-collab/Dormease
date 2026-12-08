import 'package:flutter/material.dart';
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
    final mess = service.messData;
    final menu = mess.todayMenu;

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Mess Dues Summary Banner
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
                      Text('Monthly Mess Fee', style: TextStyle(color: Colors.white70)),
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
                      '100% Veg Meals',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            const Text("Today's Mess Menu", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.darkNavyText)),
            const SizedBox(height: 12),

            _mealCard('Breakfast', '07:30 AM - 09:30 AM', menu.breakfast, Icons.wb_sunny_outlined, Colors.orange),
            _mealCard('Lunch', '12:30 PM - 02:30 PM', menu.lunch, Icons.wb_sunny, Colors.amber.shade800),
            _mealCard('Evening Snacks', '05:00 PM - 06:00 PM', menu.snacks, Icons.free_breakfast_outlined, Colors.brown),
            _mealCard('Dinner', '08:00 PM - 09:30 PM', menu.dinner, Icons.nights_stay_outlined, Colors.indigo),

            const SizedBox(height: 24),

            // Meal Feedback Form Card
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
                              DropdownMenuItem(value: 'Snacks', child: Text('Evening Snacks')),
                              DropdownMenuItem(value: 'Dinner', child: Text('Dinner')),
                            ],
                            onChanged: (val) { if (val != null) setState(() => _selectedMeal = val); },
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
                        hintText: 'e.g., Food quality was excellent today!',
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
}
